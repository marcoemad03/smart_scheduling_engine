// Sends clock-in/clock-out reminders and push notifications.
//
// Runs every few minutes from GitHub Actions (.github/workflows/notify.yml),
// because the free Firebase plan has no Cloud Functions. Needs the
// FIREBASE_SERVICE_ACCOUNT secret (service-account JSON).
//
// Every reminder is logged in reminderLog/{assignmentId}_{in|out} with an
// atomic create, so overlapping or repeated runs never send twice.

import { cert, initializeApp } from 'firebase-admin/app';
import { FieldValue, getFirestore, Timestamp } from 'firebase-admin/firestore';
import { getMessaging } from 'firebase-admin/messaging';
import { dueReminders, notificationText, readSettings, reminderText, requestText } from './lib.mjs';

const APP_URL = 'https://smart-scheduling-engine.web.app';
const DAY = 24 * 60 * 60 * 1000;

const key = process.env.FIREBASE_SERVICE_ACCOUNT;
if (!key) {
  console.log('FIREBASE_SERVICE_ACCOUNT is not set; nothing to do.');
  process.exit(0);
}
initializeApp({ credential: cert(JSON.parse(key)) });
const db = getFirestore();
const messaging = getMessaging();

let stats = { reminders: 0, pushed: 0, failures: 0 };
let errors = [];

/**
 * Push to every saved device of one employee; forgets dead addresses.
 * [ttlSeconds] drops the message if the phone stays offline longer (a
 * reminder that arrives hours late is useless).
 */
async function push(employeeId, message, link, ttlSeconds, tag) {
  const uid = (await employee(employeeId))?.authUid ?? '';
  if (!uid) return 0;
  return pushToUid(uid, message, link, ttlSeconds, tag);
}

const employeeCache = new Map();
async function employee(id) {
  if (!employeeCache.has(id)) {
    const d = await db.collection('employees').doc(id).get();
    employeeCache.set(id, d.exists ? d.data() : null);
  }
  return employeeCache.get(id);
}

/**
 * [tag] is the notification's id: the app shows the same id the moment it
 * arrives while open, so a device never shows it twice.
 */
async function pushToUid(uid, { title, body }, link, ttlSeconds, tag) {
  const snap = await db.collection('pushTokens').where('uid', '==', uid).get();
  const tokens = snap.docs.map((d) => d.id);
  if (tokens.length === 0) return 0;
  const res = await messaging.sendEachForMulticast({
    tokens,
    notification: { title, body },
    webpush: {
      headers: { Urgency: 'high', TTL: String(ttlSeconds) },
      notification: {
        icon: `${APP_URL}/icons/Icon-192.png`,
        badge: `${APP_URL}/icons/badge-96.png`,
        dir: 'rtl',
        lang: 'ar',
        ...(tag ? { tag } : {}),
      },
      fcmOptions: { link },
    },
  });
  const dead = [];
  res.responses.forEach((r, i) => {
    const code = r.error?.code ?? '';
    if (code === 'messaging/registration-token-not-registered' ||
        code === 'messaging/invalid-registration-token' ||
        code === 'messaging/invalid-argument') dead.push(tokens[i]);
    else if (r.error) errors.push(`push ${uid}: ${code} ${r.error.message}`);
  });
  await Promise.all(dead.map((t) => db.collection('pushTokens').doc(t).delete()));
  stats.pushed += res.successCount;
  return res.successCount;
}

async function sendReminders(now, settings) {
  if (!settings.enabled) return;

  const snap = await db.collection('weeklySchedules')
    .where('weekStartDate', '>=', Timestamp.fromMillis(now - 8 * DAY))
    .where('weekStartDate', '<=', Timestamp.fromMillis(now + DAY))
    .get();
  const schedules = snap.docs.map((d) => {
    const s = d.data();
    return {
      status: s.status,
      assignments: (s.assignments ?? []).map((a) => ({
        ...a,
        start: a.startDateTime?.toMillis?.(),
        end: a.endDateTime?.toMillis?.(),
      })),
    };
  });
  const due = dueReminders(now, schedules, settings);
  if (due.length === 0) return;

  const employees = await db.collection('employees').get();
  const people = new Map(employees.docs.map((d) => [d.id, d.data()]));
  for (const [id, data] of people) employeeCache.set(id, data);

  for (const r of due) {
    const a = r.assignment;
    const person = people.get(a.employeeId);
    if (!person || person.isActive === false) continue;
    try {
      // Claim the reminder first; a second run sees the log and skips it.
      try {
        await db.collection('reminderLog').doc(r.key).create({
          employeeId: a.employeeId, kind: r.kind, at: Timestamp.fromMillis(r.at),
          sentAt: FieldValue.serverTimestamp(),
        });
      } catch (e) {
        if (e.code === 6 || /already exists/i.test(e.message)) continue;
        throw e;
      }

      const text = reminderText(r.kind, person.firstName);
      stats.reminders++;

      // A read record in the app (no unread badge), then the push itself.
      await db.collection('notifications').add({
        userId: a.employeeId, title: text.title, body: text.body,
        type: r.kind === 'in' ? 'clock_in_reminder' : 'clock_out_reminder',
        isRead: true, createdAt: Timestamp.now(), pushedAt: Timestamp.now(),
        from: Timestamp.fromMillis(a.start), to: Timestamp.fromMillis(a.end),
      });
      await push(a.employeeId, text, `${APP_URL}/#/employee/attendance`, 30 * 60);
    } catch (e) {
      stats.failures++;
      errors.push(`${r.key}: ${e.message}`);
    }
  }
}

/** Answers "test notification" taps: pushes to that user's own devices. */
async function answerPushTests() {
  const snap = await db.collection('pushTests').get();
  for (const d of snap.docs) {
    const { title, body } = d.data();
    try {
      await d.ref.delete();
      await pushToUid(d.id, { title: String(title ?? ''), body: String(body ?? '') },
        `${APP_URL}/#/employee/notifications`, 30 * 60);
    } catch (e) {
      stats.failures++;
      errors.push(`push test ${d.id}: ${e.message}`);
    }
  }
}

/** Pushes the app's own notifications (schedule published, decisions…). */
async function pushNewNotifications(now, general) {
  const snap = await db.collection('notifications')
    .where('createdAt', '>=', Timestamp.fromMillis(now - DAY))
    .get();
  for (const d of snap.docs) {
    const n = d.data();
    if (n.pushedAt || !n.userId) continue;
    // Already read in the app (it was open): a late push would only repeat it.
    if (n.isRead) {
      await d.ref.update({ pushedAt: Timestamp.now() }).catch(() => {});
      continue;
    }
    try {
      // Scheduled runs can be hours apart, so look back a full day; pushedAt
      // keeps each one to a single push. Mark first so a failure never repeats the push every five minutes.
      await d.ref.update({ pushedAt: Timestamp.now() });
      await push(n.userId, notificationText(n, general.timezone || 'Africa/Cairo'),
        `${APP_URL}/#/employee/notifications`, DAY / 1000, d.id);
    } catch (e) {
      stats.failures++;
      errors.push(`notification ${d.id}: ${e.message}`);
    }
  }
}

/**
 * Tells the managers (admins and supervisors) about new leave and swap
 * requests from employees. Each request is announced once
 * (managerNotifiedAt); requests older than a day are never announced late.
 */
async function notifyManagersOfRequests(now) {
  const kinds = [
    ['leaveRequests', 'leave', '/admin/leaves'],
    ['swapRequests', 'swap', '/admin/swaps'],
  ];
  let managers = null;
  for (const [collection, kind, route] of kinds) {
    const snap = await db.collection(collection)
      .where('status', '==', 'pending')
      .get();
    for (const d of snap.docs) {
      const r = d.data();
      const created = r.createdAt?.toMillis?.() ?? 0;
      if (r.managerNotifiedAt || created < now - DAY) continue;
      try {
        await d.ref.update({ managerNotifiedAt: Timestamp.now() });
        if (managers === null) {
          const users = await db.collection('users').get();
          managers = users.docs
            .filter((u) => ['admin', 'supervisor'].includes(String(u.data().role ?? '').trim().toLowerCase())
              && u.data().isActive !== false)
            .map((u) => u.id);
        }
        const who = await employee(kind === 'leave' ? r.employeeId : r.requestingEmployeeId);
        const text = requestText(kind, who?.firstName ?? '', r);
        for (const uid of managers) {
          await pushToUid(uid, text, `${APP_URL}/#${route}`, DAY / 1000, `${kind}_${d.id}`);
        }
        stats.pushed += managers.length;
      } catch (e) {
        stats.failures++;
        errors.push(`${kind} request ${d.id}: ${e.message}`);
      }
    }
  }
}

/** One pass: reminders, new notifications, test pushes. */
async function runOnce() {
stats = { reminders: 0, pushed: 0, failures: 0 };
errors = [];
const now = Date.now();
const [remindersDoc, generalDoc] = await Promise.all([
  db.collection('systemSettings').doc('reminders').get(),
  db.collection('systemSettings').doc('default').get(),
]);
const settings = readSettings(remindersDoc.data());
const general = generalDoc.data() ?? {};

await sendReminders(now, settings);
await pushNewNotifications(now, general);
await notifyManagersOfRequests(now);
await answerPushTests();

await db.collection('systemSettings').doc('reminders').set({
  lastRunAt: Timestamp.fromMillis(now),
  lastResult: { ...stats, errors: errors.slice(0, 5) },
}, { merge: true });

console.log(JSON.stringify(stats));
for (const e of errors) console.error(e);
}

// GitHub starts scheduled runs only every few hours, so one run keeps
// checking every minute for LOOP_MINUTES (0 = a single pass). Every send is
// deduplicated (reminderLog, pushedAt, pushTests deleted), so passes are safe.
const loopMs = Number(process.env.LOOP_MINUTES || 0) * 60 * 1000;
const stopAt = Date.now() + loopMs;
do {
  try {
    await runOnce();
  } catch (e) {
    console.error(`pass failed: ${e.message}`);
    if (!loopMs) process.exitCode = 1;
  }
  if (Date.now() + 60 * 1000 >= stopAt) break;
  await new Promise((r) => setTimeout(r, 60 * 1000));
} while (true);
