import 'package:flutter_test/flutter_test.dart';
import 'package:reception_workforce_scheduler/features/notifications/domain/entities/app_notification.dart';
import 'package:reception_workforce_scheduler/features/notifications/presentation/live_alerts.dart';

AppNotification _n(String id, DateTime at, {bool read = false}) =>
    AppNotification(
      id: id,
      userId: 'e1',
      title: '',
      body: '',
      type: 'schedule_changed',
      isRead: read,
      createdAt: at,
    );

void main() {
  final clock = DateTime(2026, 12, 14, 12);
  final old = _n('week_a', clock.subtract(const Duration(minutes: 1)));

  test('first load never alerts', () {
    expect(freshNotifications(null, [old], clock), isEmpty);
  });

  test('a new notification alerts', () {
    final fresh = _n('week_b', clock);
    expect(freshNotifications([old], [fresh, old], clock), [fresh]);
  });

  test('a rewritten notification with the same id alerts again', () {
    final rewritten = _n('week_a', clock);
    expect(freshNotifications([old], [rewritten], clock), [rewritten]);
  });

  test('read, unchanged or stale notifications stay quiet', () {
    final read = _n('r', clock, read: true);
    final stale = _n('s', clock.subtract(const Duration(hours: 1)));
    expect(freshNotifications([old], [old, read, stale], clock), isEmpty);
  });
}
