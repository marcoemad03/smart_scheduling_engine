import 'package:reception_workforce_scheduler/core/widgets/error_feedback.dart';
import 'package:reception_workforce_scheduler/core/widgets/ui_kit.dart';
import 'package:reception_workforce_scheduler/features/help/help_page.dart';
import 'package:flutter/material.dart';
import 'package:reception_workforce_scheduler/features/employees/data/employees_repository.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:reception_workforce_scheduler/features/leaves/data/leaves_repository.dart';
import 'package:reception_workforce_scheduler/features/leaves/domain/entities/leave_request.dart';
import 'package:reception_workforce_scheduler/core/widgets/decision_dialogs.dart';
import 'package:reception_workforce_scheduler/features/leaves/presentation/widgets/leave_approval_dialog.dart';

class AdminLeaveRequestsPage extends ConsumerWidget {
  const AdminLeaveRequestsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(adminLeavesViewModelProvider);
    final names = ref.watch(employeeNamesProvider);
    final l10n = AppLocalizations.of(context)!;
    final typeNames = {
      LeaveType.vacation: l10n.vacation,
      LeaveType.sick: l10n.sickLeave,
      LeaveType.personal: l10n.personal,
      LeaveType.other: l10n.leaveTypeOther,
    };
    final statusNames = {
      LeaveStatus.pending: l10n.statusPending,
      LeaveStatus.approved: l10n.statusApproved,
      LeaveStatus.rejected: l10n.statusRejected,
      LeaveStatus.cancelled: l10n.statusCancelled,
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.leaveRequestsTitle),
        actions: const [PageHelpButton(), SizedBox(width: 8)],
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => AppErrorView(
          error: e,
          stack: st,
          page: 'admin-leaves',
          onRetry: () => ref.invalidate(adminLeavesViewModelProvider),
        ),
        data: (list) {
          if (list.isEmpty) {
            return EmptyState(
                icon: Icons.event_available_outlined,
                title: l10n.noLeaveRequests,
                message: l10n.emptyLeavesHint);
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: list.length,
            itemBuilder: (context, i) {
              final r = list[i];
              final pending = r.status == LeaveStatus.pending;
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Column(children: [
                  ListTile(
                    leading: const Icon(Icons.event_busy_outlined),
                    title: Text(
                        '${l10n.employeeIdLabel(employeeLabel(names, r.employeeId))} • '
                        '${DateFormat('MMM d').format(r.startDateTime)} → ${DateFormat('MMM d').format(r.endDateTime)}'),
                    subtitle: Text([
                      '${r.isDayOff ? l10n.dayOff : typeNames[r.type] ?? r.type.name} • ${r.notes.isEmpty ? l10n.noNotes : r.notes}',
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
                          onApprove: () => approveLeave(context, ref, r),
                          onReject: () => rejectLeave(context, ref, r),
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
