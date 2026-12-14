import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reception_workforce_scheduler/core/widgets/decision_dialogs.dart';
import 'package:reception_workforce_scheduler/core/widgets/error_feedback.dart';
import 'package:reception_workforce_scheduler/core/widgets/top_toast.dart';
import 'package:reception_workforce_scheduler/features/employees/data/employees_repository.dart';
import 'package:reception_workforce_scheduler/features/schedules/data/schedule_adjustments.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/widgets/studio_board.dart'
    show blockerText;
import 'package:reception_workforce_scheduler/features/swaps/data/swaps_repository.dart';
import 'package:reception_workforce_scheduler/features/swaps/domain/entities/swap_request.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';

/// Approving a swap hands the shift to a colleague in the schedule itself
/// (F23): the manager picks who, from the people who can take it.
Future<void> approveSwap(
    BuildContext context, WidgetRef ref, SwapRequest swap) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context)!;
  final name = await showDialog<String>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _SwapApprovalDialog(swap: swap),
  );
  if (name == null) return;
  messenger.showTop(SnackBar(content: Text(l10n.swapApprovedDone(name))));
}

/// Rejects with an optional note.
Future<void> rejectSwap(
    BuildContext context, WidgetRef ref, SwapRequest swap) async {
  final l10n = AppLocalizations.of(context)!;
  final messenger = ScaffoldMessenger.of(context);
  final note = await askRejectNote(context, l10n.swapRejectTitle);
  if (note == null || !context.mounted) return;
  try {
    await ref
        .read(adminSwapsViewModelProvider.notifier)
        .act(swapId: swap.swapId, approve: false, adminNotes: note);
    messenger.showTop(SnackBar(content: Text(l10n.requestRejectedDone)));
  } catch (e, st) {
    if (context.mounted) {
      await showOperationError(context, e, st,
          page: 'admin-swaps', operation: 'reject');
    }
  }
}

class _SwapApprovalDialog extends ConsumerStatefulWidget {
  const _SwapApprovalDialog({required this.swap});
  final SwapRequest swap;

  @override
  ConsumerState<_SwapApprovalDialog> createState() =>
      _SwapApprovalDialogState();
}

class _SwapApprovalDialogState extends ConsumerState<_SwapApprovalDialog> {
  late final Future<SwapPlan> _plan;
  String? _picked;
  final _notes = TextEditingController();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _plan = ref.read(scheduleAdjustmentsProvider).planSwap(
          assignmentId: widget.swap.assignmentId,
          shiftStart: widget.swap.preferredDatetime,
          requestedEmployeeId: widget.swap.targetEmployeeId,
        );
  }

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  String? _defaultPick(SwapPlan plan) {
    final asked = widget.swap.targetEmployeeId;
    if (plan.options.any((c) => c.employee.id == asked)) return asked;
    return plan.options.isEmpty ? null : plan.options.first.employee.id;
  }

  Future<void> _approve(SwapPlan plan, String to, String name) async {
    setState(() => _busy = true);
    try {
      await ref.read(scheduleAdjustmentsProvider).moveShift(
            assignmentId: plan.shift!.id,
            shiftStart: plan.shift!.startDateTime,
            toEmployeeId: to,
          );
      await ref.read(adminSwapsViewModelProvider.notifier).act(
            swapId: widget.swap.swapId,
            approve: true,
            targetEmployeeId: to,
            adminNotes: _notes.text.trim(),
          );
      if (mounted) Navigator.pop(context, name);
    } catch (e, st) {
      if (!mounted) return;
      setState(() => _busy = false);
      await showOperationError(context, e, st,
          page: 'admin-swaps', operation: 'approve');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final names = ref.watch(employeeNamesProvider);
    String nameOf(String id) => employeeLabel(names, id);
    return FutureBuilder<SwapPlan>(
      future: _plan,
      builder: (context, snap) {
        final loading = snap.connectionState != ConnectionState.done;
        final plan = snap.data;
        if (plan != null && _picked == null) _picked = _defaultPick(plan);
        final canApprove = !loading &&
            !_busy &&
            plan?.shift != null &&
            (_picked ?? '').isNotEmpty;
        final error = Theme.of(context).colorScheme.error;
        return AlertDialog(
          title: Text(l10n.swapApproveTitle),
          content: SizedBox(
            width: 440,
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
                          Text(friendlyError(l10n, snap.error!),
                              style: TextStyle(color: error))
                        else if (plan!.shift == null)
                          Text(l10n.swapShiftGone,
                              style: TextStyle(color: error))
                        else ...[
                          Text(
                            '${nameOf(plan.shift!.employeeId)} • '
                            '${shiftWindowLabel(l10n, plan.shift!.startDateTime, plan.shift!.endDateTime)}',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          if (widget.swap.notes.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(widget.swap.notes),
                          ],
                          const SizedBox(height: 12),
                          if (plan.requestedBlocker != null) ...[
                            Text(
                              l10n.swapRequestedBusy(
                                  nameOf(widget.swap.targetEmployeeId),
                                  blockerText(l10n, plan.requestedBlocker!)),
                              style: TextStyle(color: error),
                            ),
                            const SizedBox(height: 8),
                          ],
                          if (plan.options.isEmpty)
                            Text(l10n.swapNoOneFree,
                                style: TextStyle(color: error))
                          else
                            DropdownButtonFormField<String>(
                              initialValue: _picked,
                              isExpanded: true,
                              decoration:
                                  InputDecoration(labelText: l10n.swapWhoTakes),
                              items: [
                                for (final c in plan.options)
                                  DropdownMenuItem(
                                    value: c.employee.id,
                                    child: Text(c.employee.fullName.isEmpty
                                        ? nameOf(c.employee.id)
                                        : c.employee.fullName),
                                  ),
                              ],
                              onChanged: _busy
                                  ? null
                                  : (v) => setState(() => _picked = v),
                            ),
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
              onPressed: canApprove
                  ? () => _approve(plan!, _picked!, nameOf(_picked!))
                  : null,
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
}
