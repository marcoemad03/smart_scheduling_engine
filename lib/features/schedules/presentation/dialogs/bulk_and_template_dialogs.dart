import 'package:flutter/material.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/entities/schedule_entities.dart';
import 'package:reception_workforce_scheduler/features/areas/domain/entities/reception_area.dart';
import 'package:reception_workforce_scheduler/features/employees/domain/entities/employee.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/providers/scheduler_providers.dart';

class BulkAssignDialog extends ConsumerStatefulWidget {
  final DateTime date;
  final List<Employee> employees;
  final List<ReceptionArea> areas;

  const BulkAssignDialog({
    super.key,
    required this.date,
    required this.employees,
    required this.areas,
  });

  @override
  ConsumerState<BulkAssignDialog> createState() => _BulkAssignDialogState();
}

class _BulkAssignDialogState extends ConsumerState<BulkAssignDialog> {
  final Set<String> selectedEmployeeIds = {};
  String? areaId;
  late DateTime selectedDate = widget.date;
  TimeOfDay startTime = const TimeOfDay(hour: 8, minute: 0);
  TimeOfDay endTime = const TimeOfDay(hour: 16, minute: 0);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.bulkAssignTitle),
      content: SizedBox(
        width: 460,
        height: 460,
        child: Column(
          children: [
            DropdownButtonFormField<String>(
              key: ValueKey<Object?>(areaId),
              initialValue: areaId,
              decoration: InputDecoration(labelText: l10n.colArea),
              items: widget.areas
                  .map((a) =>
                      DropdownMenuItem(value: a.areaId, child: Text(a.name)))
                  .toList(),
              onChanged: (v) => setState(() => areaId = v),
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: () async {
                final weekStart = DateTime(widget.date.year, widget.date.month,
                    widget.date.day - (widget.date.weekday - 1));
                final d = await showDatePicker(
                  context: context,
                  initialDate: selectedDate,
                  firstDate: weekStart,
                  lastDate: weekStart.add(const Duration(days: 6)),
                );
                if (d != null) setState(() => selectedDate = d);
              },
              child: InputDecorator(
                decoration: InputDecoration(labelText: l10n.colDate),
                child: Text(DateFormat('EEE, MMM d').format(selectedDate)),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () async {
                      final t = await showTimePicker(
                          context: context, initialTime: startTime);
                      if (t != null) setState(() => startTime = t);
                    },
                    child: InputDecorator(
                      decoration: InputDecoration(labelText: l10n.startTime),
                      child: Text(startTime.format(context)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: InkWell(
                    onTap: () async {
                      final t = await showTimePicker(
                          context: context, initialTime: endTime);
                      if (t != null) setState(() => endTime = t);
                    },
                    child: InputDecorator(
                      decoration: InputDecoration(labelText: l10n.endTime),
                      child: Text(endTime.format(context)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(l10n.selectEmployees,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: widget.employees.length,
                itemBuilder: (context, index) {
                  final e = widget.employees[index];
                  final selected = selectedEmployeeIds.contains(e.id);
                  return CheckboxListTile(
                    value: selected,
                    title: Text(e.fullName),
                    onChanged: (v) {
                      setState(() {
                        if (v == true) {
                          selectedEmployeeIds.add(e.id);
                        } else {
                          selectedEmployeeIds.remove(e.id);
                        }
                      });
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () {
            if (areaId == null || selectedEmployeeIds.isEmpty) return;
            ref.read(schedulerViewModelProvider.notifier).bulkAssign(
                  employeeIds: selectedEmployeeIds.toList(),
                  areaId: areaId!,
                  date: selectedDate,
                  startTime: startTime,
                  endTime: endTime,
                );
            Navigator.of(context).pop();
          },
          child: Text(l10n.assign),
        ),
      ],
    );
  }
}

class TemplateDialog extends ConsumerStatefulWidget {
  final List<Employee> employees;
  final List<ReceptionArea> areas;

  const TemplateDialog({
    super.key,
    required this.employees,
    required this.areas,
  });

  @override
  ConsumerState<TemplateDialog> createState() => _TemplateDialogState();
}

class _TemplateDialogState extends ConsumerState<TemplateDialog> {
  final TextEditingController nameController = TextEditingController();
  bool saveMode = true;
  List<WeeklySchedule>? _templates;
  WeeklySchedule? _selected;

  @override
  void initState() {
    super.initState();
    ref.read(scheduleRepositoryProvider).getScheduleTemplates().then((t) {
      if (mounted) setState(() => _templates = t);
    }).catchError((_) {
      if (mounted) setState(() => _templates = const []);
    });
  }

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.scheduleTemplate),
      content: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SegmentedButton<bool>(
              segments: [
                ButtonSegment(value: true, label: Text(l10n.saveTemplate)),
                ButtonSegment(value: false, label: Text(l10n.applyTemplate)),
              ],
              selected: {saveMode},
              onSelectionChanged: (s) => setState(() => saveMode = s.first),
            ),
            const SizedBox(height: 16),
            if (saveMode)
              TextField(
                controller: nameController,
                decoration: InputDecoration(labelText: l10n.templateName),
              )
            else if (_templates == null)
              const Padding(
                padding: EdgeInsets.all(12),
                child: CircularProgressIndicator(),
              )
            else if (_templates!.isEmpty)
              Text(l10n.noSavedTemplates)
            else ...[
              Text(l10n.applyTemplateQuestion),
              const SizedBox(height: 8),
              SizedBox(
                height: 200,
                child: RadioGroup<WeeklySchedule>(
                  groupValue: _selected,
                  onChanged: (v) => setState(() => _selected = v),
                  child: ListView(
                    children: [
                      for (final t in _templates!)
                        RadioListTile<WeeklySchedule>(
                          dense: true,
                          value: t,
                          title: Text(
                              '${DateFormat('MMM d, yyyy').format(t.weekStartDate)} • ${t.assignments.length}'),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () {
            if (saveMode) {
              if (nameController.text.isEmpty) return;
              ref
                  .read(schedulerViewModelProvider.notifier)
                  .saveAsTemplate(nameController.text);
            } else {
              final picked = _selected;
              if (picked == null) return;
              ref
                  .read(schedulerViewModelProvider.notifier)
                  .applyTemplate(picked);
            }
            Navigator.of(context).pop();
          },
          child: Text(saveMode ? l10n.save : l10n.apply),
        ),
      ],
    );
  }
}
