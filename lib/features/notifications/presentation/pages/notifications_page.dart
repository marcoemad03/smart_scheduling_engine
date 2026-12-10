import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:reception_workforce_scheduler/core/theme/app_theme.dart';
import 'package:reception_workforce_scheduler/core/widgets/ui_kit.dart';
import 'package:reception_workforce_scheduler/features/help/help_page.dart';
import 'package:reception_workforce_scheduler/features/notifications/domain/entities/app_notification.dart';
import 'package:reception_workforce_scheduler/features/notifications/presentation/providers/notification_providers.dart';
import 'package:reception_workforce_scheduler/features/notifications/presentation/widgets/push_card.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';

class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final async = ref.watch(myNotificationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.notificationsTitle),
        actions: const [PageHelpButton(), SizedBox(width: 8)],
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorState(
          message: l10n.errorPrefix('$e'),
          retryLabel: l10n.tryAgain,
          onRetry: () => ref.invalidate(myNotificationsProvider),
        ),
        data: (list) {
          if (list.isEmpty) {
            return Column(
              children: [
                const Padding(
                  padding: EdgeInsets.all(AppSpacing.md),
                  child: PushCard(),
                ),
                Expanded(
                  child: EmptyState(
                      icon: Icons.notifications_none,
                      title: l10n.noNotificationsYet),
                ),
              ],
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: list.length + 1,
            itemBuilder: (context, i) =>
                i == 0 ? const PushCard() : _NotificationCard(list[i - 1]),
          );
        },
      ),
    );
  }
}

class _NotificationCard extends ConsumerWidget {
  final AppNotification n;
  const _NotificationCard(this.n);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final text = describeNotification(l10n, n);
    final when = DateFormat.MMMd(l10n.localeName).add_Hm().format(n.createdAt);

    return Card(
      color: n.isRead ? null : theme.colorScheme.primaryContainer,
      child: ListTile(
        leading: Icon(_iconFor(n.type), color: theme.colorScheme.primary),
        title: Text(text.title,
            style: TextStyle(
                fontWeight: n.isRead ? FontWeight.normal : FontWeight.bold)),
        subtitle: Text([
          if (text.body.isNotEmpty) text.body,
          when,
          if (!n.isRead) l10n.ntUnread,
        ].join('\n')),
        isThreeLine: true,
        onTap: () {
          if (!n.isRead) {
            ref.read(notificationRepositoryProvider).markRead(n.id);
          }
          final target = switch (n.type) {
            'schedule_published' || 'schedule_changed' => n.weekStart == null
                ? '/employee/schedule'
                : '/employee/schedule?week=${DateFormat('yyyy-MM-dd').format(n.weekStart!)}',
            'leave_approved' || 'leave_rejected' => '/employee/leaves',
            'swap_approved' || 'swap_rejected' => '/employee/swaps',
            'clock_in_reminder' ||
            'clock_out_reminder' =>
              '/employee/attendance',
            _ => null,
          };
          if (target != null) context.go(target);
        },
      ),
    );
  }

  IconData _iconFor(String type) => switch (type) {
        'schedule_published' => Icons.calendar_month,
        'schedule_changed' => Icons.edit_calendar,
        'leave_approved' || 'leave_rejected' => Icons.event_busy,
        'swap_approved' || 'swap_rejected' => Icons.swap_horiz,
        'clock_in_reminder' => Icons.fingerprint,
        'clock_out_reminder' => Icons.logout,
        _ => Icons.notifications,
      };
}

/// The notification's text in the reader's language. Old notifications that
/// carry their own title and body keep them.
({String title, String body}) describeNotification(
    AppLocalizations l10n, AppNotification n) {
  final fmt = DateFormat.MMMd(l10n.localeName);
  String range() {
    if (n.from == null) return '';
    final to = n.to;
    if (to == null || DateUtils.isSameDay(n.from, to))
      return fmt.format(n.from!);
    return '${fmt.format(n.from!)} – ${fmt.format(to)}';
  }

  String week() {
    if (n.weekStart == null) return '';
    final date = fmt.format(n.weekStart!);
    final shifts = n.shifts ?? 0;
    return shifts == 0
        ? l10n.ntWeekNone(date)
        : l10n.ntWeekShifts(date, shifts);
  }

  return switch (n.type) {
    'schedule_published' => (title: l10n.ntPublished, body: week()),
    'schedule_changed' => (title: l10n.ntChanged, body: week()),
    'leave_approved' => (title: l10n.ntLeaveApproved, body: range()),
    'leave_rejected' => (title: l10n.ntLeaveRejected, body: range()),
    'swap_approved' => (title: l10n.ntSwapApproved, body: range()),
    'swap_rejected' => (title: l10n.ntSwapRejected, body: range()),
    _ => (title: n.title, body: n.body),
  };
}
