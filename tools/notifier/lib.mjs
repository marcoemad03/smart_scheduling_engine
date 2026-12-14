// Pure logic for the reminder sender: no Firebase, no network. Tested by
// test.mjs.

const MINUTE = 60 * 1000;

/**
 * GitHub starts scheduled runs late by a few minutes, sometimes more. A
 * reminder whose moment just passed is still useful (the person is arriving
 * or leaving right now), so a late run may still send it within this grace.
 */
export const GRACE_MINUTES = 10;

/** Default reminder options (matches ReminderSettings in the app). */
export const defaultSettings = {
  enabled: true,
  minutesBeforeStart: 5,
  minutesBeforeEnd: 5,
};

export function readSettings(data) {
  const d = data ?? {};
  const minutes = (v, fallback) => {
    const n = Number.isFinite(v) ? Math.trunc(v) : fallback;
    return Math.min(180, Math.max(1, n));
  };
  return {
    enabled: d.enabled ?? defaultSettings.enabled,
    minutesBeforeStart: minutes(d.minutesBeforeStart, defaultSettings.minutesBeforeStart),
    minutesBeforeEnd: minutes(d.minutesBeforeEnd, defaultSettings.minutesBeforeEnd),
  };
}

/**
 * Reminders whose sending window is open right now: from `lead` minutes
 * before the shift starts (or ends) until GRACE_MINUTES after.
 *
 * @param {number} now epoch ms
 * @param {Array<{status?: string, assignments?: Array}>} schedules with
 *   assignment times already converted to epoch ms (`start`, `end`)
 */
export function dueReminders(now, schedules, settings) {
  const due = [];
  for (const s of schedules) {
    if (s.status !== 'published') continue;
    for (const a of s.assignments ?? []) {
      if (!a.assignmentId || !a.employeeId) continue;
      if (a.status === 'cancelled') continue;
      const windows = [
        ['in', a.start, settings.minutesBeforeStart],
        ['out', a.end, settings.minutesBeforeEnd],
      ];
      for (const [kind, at, lead] of windows) {
        if (!Number.isFinite(at)) continue;
        if (now >= at - lead * MINUTE && now < at + GRACE_MINUTES * MINUTE) {
          due.push({ kind, at, assignment: a, key: `${a.assignmentId}_${kind}` });
        }
      }
    }
  }
  return due;
}

/** The manager's wording for the clock-in and clock-out reminders. */
export function reminderText(kind, firstName) {
  const name = (firstName ?? '').trim();
  return kind === 'in'
    ? {
        title: 'تذكير بصمة الحضور',
        body: `صباح الخير ${name} متنساش تبصم وانت داخل`.replace(/\s+/g, ' ').trim(),
      }
    : {
        title: 'تذكير بصمة الانصراف',
        body: `متنساش تبصم وانت خارج عشان ميتخصملكش اليوم 😂، سلام ${name}`.trim(),
      };
}

function formatDate(ms, timeZone) {
  try {
    return new Intl.DateTimeFormat('ar-EG-u-nu-latn', { day: 'numeric', month: 'short', timeZone })
      .format(new Date(ms));
  } catch {
    return new Date(ms).toISOString().slice(0, 10);
  }
}

/** Push text for an in-app notification written by the app. */
export function notificationText(n, timeZone) {
  const ms = (v) => (v && typeof v.toMillis === 'function' ? v.toMillis() : v);
  const date = (v) => (ms(v) ? formatDate(ms(v), timeZone) : '');
  const week = () => {
    const d = date(n.weekStart);
    if (!d) return '';
    const count = n.shifts ?? 0;
    return count === 0 ? `ملكش ورديات في أسبوع ${d}.` : `عدد ورديّاتك في أسبوع ${d}: ${count}`;
  };
  const range = () => {
    const a = date(n.from);
    const b = date(n.to);
    return a && b && a !== b ? `${a} – ${b}` : a;
  };
  switch (n.type) {
    case 'schedule_published': return { title: 'جدولك الجديد اتنشر', body: week() };
    case 'schedule_changed': return { title: 'جدولك اتغيّر', body: week() };
    case 'leave_approved': return { title: 'تمت الموافقة على إجازتك', body: range() };
    case 'leave_rejected': return { title: 'طلب الإجازة اترفض', body: range() };
    case 'swap_approved': return { title: 'تمت الموافقة على التبديل', body: range() };
    case 'swap_rejected': return { title: 'طلب التبديل اترفض', body: range() };
    case 'shift_assigned': return { title: 'اتضافتلك وردية جديدة', body: range() };
    default: return { title: n.title || 'إشعار جديد', body: n.body || '' };
  }
}

/** Push text for managers about a new employee request. */
export function requestText(kind, firstName, r) {
  const who = firstName || 'موظف';
  const day = (ts) => {
    const ms = ts?.toMillis?.();
    if (!ms) return '';
    return new Intl.DateTimeFormat('ar-EG-u-nu-latn', { day: 'numeric', month: 'long', timeZone: 'Africa/Cairo' }).format(new Date(ms));
  };
  if (kind === 'leave') {
    return { title: `طلب إجازة جديد من ${who}`, body: `من ${day(r.startDateTime)} — افتح «الإجازات» للموافقة أو الرفض.` };
  }
  return { title: `طلب تبديل جديد من ${who}`, body: `وردية ${day(r.preferredDatetime)} — افتح «تبديل الورديات» للموافقة أو الرفض.` };
}
