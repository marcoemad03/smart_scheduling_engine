import 'package:reception_workforce_scheduler/features/notifications/domain/entities/app_notification.dart';

/// Notifications that just arrived while the app is open and deserve a
/// system notification right away, without waiting for the push sender.
///
/// [before] is the previous list; null means this is the first load, which
/// never alerts (those are old news). A notification counts as new when its
/// id was not there before, or when it was rewritten since (a week's
/// "schedule changed" notice reuses its id). Anything read or older than
/// [maxAge] is skipped.
List<AppNotification> freshNotifications(
  List<AppNotification>? before,
  List<AppNotification> now,
  DateTime clock, {
  Duration maxAge = const Duration(minutes: 15),
}) {
  if (before == null) return const [];
  final seen = {for (final n in before) n.id: n.createdAt};
  return [
    for (final n in now)
      if (!n.isRead &&
          clock.difference(n.createdAt) <= maxAge &&
          (seen[n.id] == null || n.createdAt.isAfter(seen[n.id]!)))
        n,
  ];
}
