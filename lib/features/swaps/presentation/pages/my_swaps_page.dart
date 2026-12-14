import 'package:reception_workforce_scheduler/core/widgets/error_feedback.dart';
import 'package:reception_workforce_scheduler/core/widgets/top_toast.dart';
import 'package:reception_workforce_scheduler/core/widgets/ui_kit.dart';
import 'package:reception_workforce_scheduler/features/help/help_page.dart';
import 'package:flutter/material.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:reception_workforce_scheduler/core/utils/date_time_utils.dart';
import 'package:reception_workforce_scheduler/features/swaps/data/swaps_repository.dart';
import 'package:reception_workforce_scheduler/features/swaps/domain/entities/swap_request.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/providers/employee_schedule_providers.dart';
import 'package:reception_workforce_scheduler/core/widgets/decision_dialogs.dart';
import 'package:reception_workforce_scheduler/features/employees/data/employees_repository.dart';
import 'package:reception_workforce_scheduler/features/employees/domain/entities/employee.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/entities/schedule_entities.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/services/schedule_changes.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/services/schedule_generator.dart';
import 'package:reception_workforce_scheduler/features/settings/data/system_settings_repository.dart';
import 'package:reception_workforce_scheduler/features/settings/domain/entities/system_settings.dart';

/// Employee page: request a shift swap for one of MY published shifts and
/// view swap request history.
class MySwapsPage extends ConsumerWidget {
  const MySwapsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final employeeId = ref.watch(currentEmployeeIdProvider);
    final swapsAsync = ref.watch(mySwapsViewModelProvider);
    final weekAsync =
        ref.watch(myWeekProvider(DateTimeUtils.getStartOfWeek(DateTime.now())));
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.swapShift),
        actions: const [PageHelpButton(), SizedBox(width: 8)],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.swap_horiz),
        label: Text(l10n.requestSwap),
        onPressed: () async {
          final week = weekAsync.asData?.value;
          if (week == null) return;
          final myShifts = week
              .myAssignments(employeeId)
              .where((a) => a.startDateTime.isAfter(DateTime.now()))
              .toList()
            ..sort((a, b) => a.startDateTime.compareTo(b.startDateTime));
          if (myShifts.isEmpty) {
            ScaffoldMessenger.of(context)
                .showTop(SnackBar(content: Text(l10n.noUpcomingShiftsSwap)));
            return;
          }
          _showSwapDialog(
              context, ref, myShifts, week.publishedSchedule!.assignments);
        },
      ),
      body: swapsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => AppErrorView(
          error: e,
          stack: st,
          page: 'my-swaps',
          onRetry: () => ref.invalidate(mySwapsViewModelProvider),
        ),
        data: (list) {
          if (list.isEmpty) {
            return EmptyState(
                icon: Icons.swap_horiz_outlined,
                title: l10n.noSwapRequestsYet,
                message: l10n.emptyMySwapsHint);
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: list.length,
            itemBuilder: (context, i) {
              final r = list[i];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: const Icon(Icons.swap_horiz_outlined),
                  title: Text(l10n.shiftOn(DateFormat('EEE, MMM d • HH:mm')
                      .format(r.preferredDatetime))),
                  subtitle: Text([
                    r.notes.isEmpty
                        ? l10n.requestedOn(
                            DateFormat('MMM d').format(r.createdAt))
                        : r.notes,
                    if (r.adminNotes.isNotEmpty) l10n.managerNote(r.adminNotes),
                  ].join('\n')),
                  trailing: _statusChip(context, r.status),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _statusChip(BuildContext context, SwapStatus status) {
    final l10n = AppLocalizations.of(context)!;
    final color = switch (status) {
      SwapStatus.approved => Colors.green,
      SwapStatus.rejected => Colors.red,
      SwapStatus.cancelled => Colors.grey,
      SwapStatus.pending => Colors.orange,
    };
    final label = switch (status) {
      SwapStatus.approved => l10n.statusApproved,
      SwapStatus.rejected => l10n.statusRejected,
      SwapStatus.cancelled => l10n.statusCancelled,
      SwapStatus.pending => l10n.statusPending,
    };
    return Chip(
      backgroundColor: color.withValues(alpha: 0.15),
      label: Text(label,
          style: TextStyle(
              color: color, fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }

  void _showSwapDialog(BuildContext context, WidgetRef ref,
      List<ScheduleAssignment> myShifts, List<ScheduleAssignment> week) {
    final l10n = AppLocalizations.of(context)!;
    var selected = myShifts.first;
    var colleague = '';
    final notesController = TextEditingController();
    final employees =
        ref.read(employeesViewModelProvider).valueOrNull ?? const <Employee>[];
    final settings = ref.read(systemSettingsViewModelProvider).valueOrNull ??
        SystemSettings.defaults();
    // Colleagues who are free by the schedule's rules. Leaves and
    // availability are private, so the manager still checks those.
    List<GapCandidate> free(ScheduleAssignment shift) => colleaguesFor(
          shift: shift,
          employees: employees,
          week: week,
          settings: settings,
        );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.requestShiftSwap),
        content: SizedBox(
          width: 380,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(l10n.selectYourShift)),
            StatefulBuilder(builder: (ctx2, setDialog) {
              final options = free(selected);
              if (!options.any((c) => c.employee.id == colleague)) {
                colleague = '';
              }
              return Column(mainAxisSize: MainAxisSize.min, children: [
                DropdownButton<ScheduleAssignment>(
                  value: selected,
                  isExpanded: true,
                  items: myShifts
                      .map((s) => DropdownMenuItem(
                            value: s,
                            child: Text(shiftWindowLabel(
                                l10n, s.startDateTime, s.endDateTime)),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDialog(() => selected = v);
                  },
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  key: ValueKey(selected.id),
                  initialValue: colleague,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: l10n.swapPickColleague,
                    helperText: l10n.swapColleagueHint,
                  ),
                  items: [
                    DropdownMenuItem(
                        value: '', child: Text(l10n.swapAnyColleague)),
                    for (final c in options)
                      DropdownMenuItem(
                          value: c.employee.id,
                          child: Text(c.employee.fullName)),
                  ],
                  onChanged: (v) => setDialog(() => colleague = v ?? ''),
                ),
              ]);
            }),
            const SizedBox(height: 12),
            TextField(
              controller: notesController,
              decoration: InputDecoration(labelText: l10n.reasonColleague),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.swapApprovalNote,
              style: const TextStyle(fontSize: 11, color: Colors.grey),
            ),
          ]),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: Text(l10n.cancel)),
          FilledButton(
            onPressed: () {
              ref.read(mySwapsViewModelProvider.notifier).submit(
                    assignmentId: selected.id,
                    shiftStart: selected.startDateTime,
                    targetEmployeeId: colleague,
                    notes: notesController.text.trim(),
                  );
              Navigator.pop(ctx);
            },
            child: Text(l10n.submit),
          ),
        ],
      ),
    );
  }
}
