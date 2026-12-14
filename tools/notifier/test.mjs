import assert from 'node:assert/strict';
import { test } from 'node:test';
import { dueReminders, notificationText, readSettings, reminderText } from './lib.mjs';

const MIN = 60 * 1000;
const start = Date.UTC(2027, 0, 4, 6, 0); // 08:00 in Cairo
const end = start + 8 * 60 * MIN;
const shift = { assignmentId: 'a1', employeeId: 'e1', areaId: 'er', start, end };
const week = (status = 'published', a = shift) => [{ status, assignments: [a] }];
const settings = readSettings({});

test('clock-in reminder: from 5 minutes before until 10 after', () => {
  assert.deepEqual(dueReminders(start - 6 * MIN, week(), settings), []);
  const due = dueReminders(start - 5 * MIN, week(), settings);
  assert.equal(due.length, 1);
  assert.equal(due[0].key, 'a1_in');
  // A GitHub run that starts a little late still sends it.
  assert.equal(dueReminders(start + 9 * MIN, week(), settings)[0].kind, 'in');
  assert.deepEqual(dueReminders(start + 10 * MIN, week(), settings), []);
});

test('clock-out reminder uses its own lead time', () => {
  assert.deepEqual(dueReminders(end - 6 * MIN, week(), settings), []);
  assert.equal(dueReminders(end - 5 * MIN, week(), settings)[0].key, 'a1_out');
  assert.deepEqual(dueReminders(end + 10 * MIN, week(), settings), []);
});

test('drafts and cancelled shifts get no reminder', () => {
  assert.deepEqual(dueReminders(start - 2 * MIN, week('draft'), settings), []);
  assert.deepEqual(
    dueReminders(start - 2 * MIN, week('published', { ...shift, status: 'cancelled' }), settings), []);
});

test('settings default to 5 minutes and are clamped to 1..180', () => {
  assert.deepEqual(readSettings(undefined),
    { enabled: true, minutesBeforeStart: 5, minutesBeforeEnd: 5 });
  const s = readSettings({ minutesBeforeStart: 999, minutesBeforeEnd: 0, enabled: false });
  assert.equal(s.minutesBeforeStart, 180);
  assert.equal(s.minutesBeforeEnd, 1);
  assert.equal(s.enabled, false);
});

test('reminder texts are the manager\'s exact wording with the name', () => {
  assert.equal(reminderText('in', 'أحمد').body, 'صباح الخير أحمد متنساش تبصم وانت داخل');
  assert.equal(reminderText('out', 'أحمد').body,
    'متنساش تبصم وانت خارج عشان ميتخصملكش اليوم 😂، سلام أحمد');
  assert.equal(reminderText('in', '').body, 'صباح الخير متنساش تبصم وانت داخل');
});

test('schedule notifications get readable push text', () => {
  const t = notificationText({ type: 'schedule_published', weekStart: start, shifts: 5 }, 'Africa/Cairo');
  assert.equal(t.title, 'جدولك الجديد اتنشر');
  assert.match(t.body, /5/);
  assert.equal(notificationText({ type: 'x', title: 'a', body: 'b' }).title, 'a');
});

test('managers get a clear text for new requests', async () => {
  const { requestText } = await import('./lib.mjs');
  const ts = { toMillis: () => Date.UTC(2026, 11, 16, 10) };
  const leave = requestText('leave', 'سارة', { startDateTime: ts });
  assert.match(leave.title, /طلب إجازة جديد من سارة/);
  const swap = requestText('swap', '', { preferredDatetime: ts });
  assert.match(swap.title, /طلب تبديل جديد من موظف/);
  assert.match(swap.body, /١٦|16/);
});

test('a colleague who takes over a shift gets a clear push', () => {
  const t = notificationText({ type: 'shift_assigned', from: Date.UTC(2026, 11, 16, 8) }, 'Africa/Cairo');
  assert.equal(t.title, 'اتضافتلك وردية جديدة');
  assert.ok(t.body.length > 0);
});
