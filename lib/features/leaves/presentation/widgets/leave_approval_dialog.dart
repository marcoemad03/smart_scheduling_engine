import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reception_workforce_scheduler/core/providers.dart';
import 'package:reception_workforce_scheduler/core/widgets/decision_dialogs.dart';
import 'package:reception_workforce_scheduler/core/widgets/error_feedback.dart';
import 'package:reception_workforce_scheduler/core/widgets/top_toast.dart';
import 'package:reception_workforce_scheduler/features/employees/data/employees_repository.dart';
import 'package:reception_workforce_scheduler/features/leaves/data/leaves_repository.dart';
import 'package:reception_workforce_scheduler/features/leaves/domain/entities/leave_request.dart';
import 'package:reception_workforce_scheduler/features/notifications/data/notify.dart';
import 'package:reception_workforce_scheduler/features/schedules/data/schedule_adjustments.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';

/// Approving a leave also settles the employee's shifts in that period
/// (F27): each one goes to a colleague the manager picks, or is removed and
/// shows up as a gap in the week.
Future<void> approveLeave(
    BuildContext context, WidgetRef ref, LeaveRequest leave) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context)!;
  final done = await showDialog<(int, int)>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _LeaveApprovalDialog(leave: leave),
  );
  if (done == null) return;
  messenger.showTop(
      SnackBar(content: Text(l10n.leaveApprovedDone(done.$1, done.$2))));
}

/// Rejects with an optional note.
Future<void> rejectLeave(
    BuildContext context, WidgetRef ref, LeaveRequest leave) async {
  final l10n = AppLocalizations.of(context)!;
  final messenger = ScaffoldMessenger.of(context);
  final note = await askRejectNote(context, l10n.leaveRejectTitle);
  if (note == null || !context.mounted) return;
  try {
    await ref
        .read(adminLeavesViewModelProvider.notifier)
        .act(requestId: leave.requestId, approve: false, adminNotes: note);
    messenger.showTop(SnackBar(content: Text(l10n.requestRejectedDone)));
  } catch (e, st) {
    if (context.mounted) {
      await showOperationError(context, e, st,
          page: 'admin-leaves', operation: 'reject');
    }
  }
}

class _LeaveApprovalDialog extends ConsumerStatefulWidget {
  const _LeaveApprovalDialog({required this.leave});
  final LeaveRequest leave;

  @override
  ConsumerState<_LeaveApprovalDialog> createState() =>
      _LeaveApprovalDialogState();
}

class _LeaveApprovalDialogState extends ConsumerState<_LeaveApprovalDialog> {
  late final Future<List<AffectedShift>> _shifts;
  final _choice = <String, String>{}; // assignmentId -> colleague ('' = gap)
  final _notes = TextEditingController();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _shifts = ref.read(scheduleAdjustmentsProvider).shiftsDuringLeave(
          widget.leave,
        );
  }

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _approve(List<AffectedShift>? shifts) async {
    setState(() => _busy = true);
    try {
      var moved = 0;
      var gaps = 0;
      final assigned = <(String, DateTime)>[];
      if (shifts != null && shifts.isNotEmpty) {
        final replacements = {
          for (final s in shifts)
            if ((_choice[s.shift.id] ?? '').isNotEmpty)
              s.shift.id: _choice[s.shift.id]!
        };
        gaps = await ref
            .read(scheduleAdjustmentsProvider)
            .applyLeave(widget.leave, replacements: replacements);
        moved = replacements.length;
        for (final s in shifts) {
          final to = replacements[s.shift.id];
          if (to != null) assigned.add((to, s.shift.startDateTime));
        }
      }
      await ref.read(adminLeavesViewModelProvider.notifier).act(
          requestId: widget.leave.requestId,
          approve: true,
          adminNotes: _notes.text.trim());
      notifyShiftsAssigned(ref.read(firebaseFirestoreProvider), assigned);
      if (mounted) Navigator.pop(context, (moved, gaps));
    } catch (e, st) {
      if (!mounted) return;
      setState(() => _busy = false);
      await showOperationError(context, e, st,
          page: 'admin-leaves', operation: 'approve');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final names = ref.watch(employeeNamesProvider);
    final name = employeeLabel(names, widget.leave.employeeId);
    return FutureBuilder<List<AffectedShift>>(
      future: _shifts,
      builder: (context, snap) {
        final loading = snap.connectionState != ConnectionState.done;
        final shifts = snap.data;
        return AlertDialog(
          title: Text(l10n.leaveApproveTitle),
          content: SizedBox(
            width: 460,
            child: loading
                ? const SizedBox(
                    height: 120,
                    child: Center(child: CircularProgressIndicator()))
                : SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (snap.hasError)
                          Text(l10n.leaveShiftsUnknown)
                        else if (shifts!.isEmpty)
                          Text(l10n.leaveNoShifts(name))
                        else ...[
                          Text(l10n.leaveShiftsIntro(shifts.length, name)),
                          const SizedBox(height: 12),
                          for (final s in shifts) _shiftRow(l10n, names, s),
                        ],
                        const SizedBox(height: 12),
                        TextField(
                          controller: _notes,
                          maxLines: 3,
                          minLines: 1,
                          decoration: InputDecoration(
                              labelText: l10n.decisionNotesLabel),
                        ),
                      ],
                    ),
                  ),
          ),
          actions: [
            TextButton(
              onPressed: _busy ? null : () => Navigator.pop(context),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: loading || _busy ? null : () => _approve(shifts),
              child: _busy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(l10n.decisionApprove),
            ),
          ],
        );
      },
    );
  }

  Widget _shiftRow(
      AppLocalizations l10n, Map<String, String> names, AffectedShift s) {
    final id = s.shift.id;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            shiftWindowLabel(l10n, s.shift.startDateTime, s.shift.endDateTime),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          if (s.options.isEmpty)
            Text(l10n.leaveNoOneFree,
                style: TextStyle(color: Theme.of(context).colorScheme.error))
          else
            DropdownButtonFormField<String>(
              initialValue: _choice[id] ?? '',
              isExpanded: true,
              decoration: const InputDecoration(isDense: true),
              items: [
                DropdownMenuItem(value: '', child: Text(l10n.leaveGapOption)),
                for (final c in s.options)
                  DropdownMenuItem(
                    value: c.employee.id,
                    child: Text(c.employee.fullName.isEmpty
                        ? employeeLabel(names, c.employee.id)
                        : c.employee.fullName),
                  ),
              ],
              onChanged:
                  _busy ? null : (v) => setState(() => _choice[id] = v ?? ''),
            ),
        ],
      ),
    );
  }
}
