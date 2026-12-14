import 'package:reception_workforce_scheduler/core/widgets/error_feedback.dart';
import 'package:reception_workforce_scheduler/core/widgets/ui_kit.dart';
import 'package:reception_workforce_scheduler/features/help/help_page.dart';
import 'package:flutter/material.dart';
import 'package:reception_workforce_scheduler/features/employees/data/employees_repository.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:reception_workforce_scheduler/core/widgets/decision_dialogs.dart';
import 'package:reception_workforce_scheduler/features/swaps/presentation/widgets/swap_approval_dialog.dart';
import 'package:reception_workforce_scheduler/features/swaps/data/swaps_repository.dart';
import 'package:reception_workforce_scheduler/features/swaps/domain/entities/swap_request.dart';

class AdminSwapRequestsPage extends ConsumerWidget {
  const AdminSwapRequestsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(adminSwapsViewModelProvider);
    final names = ref.watch(employeeNamesProvider);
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
                child: Column(children: [
                  ListTile(
                    leading: const Icon(Icons.swap_horiz_outlined),
                    title: Text(l10n.employeeShiftLabel(
                        employeeLabel(names, r.requestingEmployeeId),
                        DateFormat('EEE, MMM d • HH:mm')
                            .format(r.preferredDatetime))),
                    subtitle: Text([
                      r.notes.isEmpty ? l10n.noNotes : r.notes,
                      if (r.targetEmployeeId.isNotEmpty)
                        l10n.swapAskedFor(
                            employeeLabel(names, r.targetEmployeeId)),
                      if (r.adminNotes.isNotEmpty)
                        l10n.managerNote(r.adminNotes),
                    ].join('\n')),
                    trailing: pending
                        ? null
                        : Chip(
                            label:
                                Text(statusNames[r.status] ?? r.status.name)),
                  ),
                  if (pending)
                    Padding(
                      padding:
                          const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 12),
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: DecisionButtons(
                          onApprove: () => approveSwap(context, ref, r),
                          onReject: () => rejectSwap(context, ref, r),
                        ),
                      ),
                    ),
                ]),
              );
            },
          );
        },
      ),
    );
  }
}
