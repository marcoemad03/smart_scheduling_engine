import 'package:reception_workforce_scheduler/core/widgets/error_feedback.dart';
import 'package:reception_workforce_scheduler/core/widgets/ui_kit.dart';
import 'package:reception_workforce_scheduler/features/help/help_page.dart';
import 'package:flutter/material.dart';
import 'package:reception_workforce_scheduler/features/employees/data/employees_repository.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:reception_workforce_scheduler/features/notifications/presentation/providers/notification_providers.dart';
import 'package:reception_workforce_scheduler/features/swaps/data/swaps_repository.dart';
import 'package:reception_workforce_scheduler/features/swaps/domain/entities/swap_request.dart';

class AdminSwapRequestsPage extends ConsumerWidget {
  const AdminSwapRequestsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(adminSwapsViewModelProvider);
    final notifier = ref.read(adminSwapsViewModelProvider.notifier);
    final names = ref.watch(employeeNamesProvider);
    final notifications = ref.watch(notificationRepositoryProvider);
    final l10n = AppLocalizations.of(context)!;
    final statusNames = {
      SwapStatus.pending: l10n.statusPending,
      SwapStatus.approved: l10n.statusApproved,
      SwapStatus.rejected: l10n.statusRejected,
      SwapStatus.cancelled: l10n.statusCancelled,
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.swapRequestsTitle),
        actions: const [PageHelpButton(), SizedBox(width: 8)],
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => AppErrorView(
          error: e,
          stack: st,
          page: 'admin-swaps',
          onRetry: () => ref.invalidate(adminSwapsViewModelProvider),
        ),
        data: (list) {
          if (list.isEmpty) {
            return EmptyState(
                icon: Icons.swap_horiz_outlined,
                title: l10n.noSwapRequests,
                message: l10n.emptySwapsHint);
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: list.length,
            itemBuilder: (context, i) {
              final r = list[i];
              final pending = r.status == SwapStatus.pending;
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: const Icon(Icons.swap_horiz_outlined),
                  title: Text(l10n.employeeShiftLabel(
                      employeeLabel(names, r.requestingEmployeeId),
                      DateFormat('EEE, MMM d • HH:mm')
                          .format(r.preferredDatetime))),
                  subtitle: Text(r.notes.isEmpty ? l10n.noNotes : r.notes),
                  trailing: pending
                      ? Row(mainAxisSize: MainAxisSize.min, children: [
                          IconButton(
                            icon: const Icon(Icons.check_circle,
                                color: Colors.green),
                            tooltip: l10n.approve,
                            onPressed: () {
                              notifier.act(swapId: r.swapId, approve: true);
                              notifications.send(
                                userId: r.requestingEmployeeId,
                                title: l10n.swapApprovedTitle,
                                body: l10n.swapApprovedBody(DateFormat('MMM d')
                                    .format(r.preferredDatetime)),
                                type: 'swap_approved',
                              );
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.cancel, color: Colors.red),
                            tooltip: l10n.reject,
                            onPressed: () {
                              notifier.act(swapId: r.swapId, approve: false);
                              notifications.send(
                                userId: r.requestingEmployeeId,
                                title: l10n.swapRejectedTitle,
                                body: l10n.swapRejectedBody(DateFormat('MMM d')
                                    .format(r.preferredDatetime)),
                                type: 'swap_rejected',
                              );
                            },
                          ),
                        ])
                      : Chip(
                          label: Text(statusNames[r.status] ?? r.status.name)),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
