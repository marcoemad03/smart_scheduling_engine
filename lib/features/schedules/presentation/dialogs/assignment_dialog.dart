import 'package:flutter/material.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reception_workforce_scheduler/features/areas/domain/entities/reception_area.dart';
import 'package:reception_workforce_scheduler/features/employees/domain/entities/employee.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/entities/schedule_entities.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/providers/scheduler_providers.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/widgets/studio_board.dart'
    show blockerText;
import 'package:reception_workforce_scheduler/features/shifts/domain/entities/shift_template.dart';

class AssignmentDialog extends ConsumerStatefulWidget {
  final ScheduleAssignment? assignment;
  final DateTime initialDate;
  final List<Employee> employees;
  final List<ReceptionArea> areas;

  /// Area preselected when adding a new shift (ignored when editing).
  final String? initialAreaId;
  final String? initialEmployeeId;

  const AssignmentDialog({
    super.key,
    this.assignment,
    this.initialAreaId,
    this.initialEmployeeId,
    required this.initialDate,
    required this.employees,
    required this.areas,
  });

  @override
  ConsumerState<AssignmentDialog> createState() => _AssignmentDialogState();
}

class _AssignmentDialogState extends ConsumerState<AssignmentDialog> {
  late String? employeeId;
  late String? areaId;
  late TimeOfDay startTime;
  late TimeOfDay endTime;
  late String? shiftTemplateId;
  late TextEditingController notesController;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    final a = widget.assignment;
    employeeId = a?.employeeId ??
        (widget.employees.any((e) => e.id == widget.initialEmployeeId)
            ? widget.initialEmployeeId
            : (widget.employees.isNotEmpty ? widget.employees.first.id : null));
    areaId = a?.areaId ??
        (widget.areas.any((x) => x.areaId == widget.initialAreaId)
            ? widget.initialAreaId
            : (widget.areas.isNotEmpty ? widget.areas.first.areaId : null));
    startTime = a != null
        ? TimeOfDay(hour: a.startDateTime.hour, minute: a.startDateTime.minute)
        : const TimeOfDay(hour: 8, minute: 0);
    endTime = a != null
        ? TimeOfDay(hour: a.endDateTime.hour, minute: a.endDateTime.minute)
        : const TimeOfDay(hour: 16, minute: 0);
    shiftTemplateId = a?.shiftTemplateId;
    // A new shift starts as the first usual shift, not a made-up time (F14).
    if (a == null && _templates.isNotEmpty) _useTemplate(_templates.first);
    notesController = TextEditingController(text: a?.notes ?? '');
  }

  List<ShiftTemplateEntity> get _templates => ref
      .read(schedulerViewModelProvider)
      .shiftTemplates
      .where((t) => t.isActive)
      .toList()
    ..sort((a, b) => a.startMinute.compareTo(b.startMinute));

  void _useTemplate(ShiftTemplateEntity t) {
    final start = t.startMinute % 1440;
    final end = (t.startMinute + t.durationMinutes) % 1440;
    shiftTemplateId = t.templateId;
    startTime = TimeOfDay(hour: start ~/ 60, minute: start % 60);
    endTime = TimeOfDay(hour: end ~/ 60, minute: end % 60);
  }

  String _templateLabel(ShiftTemplateEntity t) {
    String hm(int m) {
      final v = m % 1440;
      return '${(v ~/ 60).toString().padLeft(2, '0')}:${(v % 60).toString().padLeft(2, '0')}';
    }

    return '${t.name} • ${hm(t.startMinute)}–${hm(t.startMinute + t.durationMinutes)}';
  }

  DateTime get _day => widget.assignment?.scheduledDate ?? widget.initialDate;

  /// Why this shift would break a rule, checked as the manager edits.
  String? _warning(AppLocalizations l10n) {
    if (employeeId == null || areaId == null) return null;
    final blocker = ref.read(schedulerViewModelProvider.notifier).blockerFor(
      employeeId!,
      areaId!,
      _combine(_day, startTime),
      _combineEnd(_day, endTime, startTime),
      ignoreAssignmentIds: {
        if (widget.assignment != null) widget.assignment!.id
      },
    );
    return blocker == null ? null : blockerText(l10n, blocker);
  }

  @override
  void dispose() {
    notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isEdit = widget.assignment != null;
    final selectedEmployee =
        widget.employees.where((e) => e.id == employeeId).firstOrNull;
    final selectedArea =
        widget.areas.where((a) => a.areaId == areaId).firstOrNull;
    final areaNotAllowed = selectedEmployee != null &&
        selectedArea != null &&
        !selectedEmployee.isAllowedInArea(selectedArea.areaId);

    return AlertDialog(
      title: Text(isEdit ? l10n.editShift : l10n.addShift),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: employeeId,
                  decoration: InputDecoration(labelText: l10n.employee),
                  items: widget.employees
                      .map((e) => DropdownMenuItem(
                            value: e.id,
                            child: Text(e.fullName),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => employeeId = v),
                  validator: (v) => v == null ? l10n.required : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: areaId,
                  decoration: InputDecoration(labelText: l10n.colArea),
                  items: widget.areas.map((a) {
                    final allowed =
                        selectedEmployee?.isAllowedInArea(a.areaId) ?? true;
                    return DropdownMenuItem(
                      value: a.areaId,
                      child: Text(
                        a.name +
                            (a.isActive ? '' : ' ${l10n.inactiveArea}') +
                            (allowed ? '' : ' (${l10n.areaNotAllowedSuffix})'),
                        style: allowed
                            ? null
                            : TextStyle(
                                color: Theme.of(context).colorScheme.error),
                      ),
                    );
                  }).toList(),
                  onChanged: (v) => setState(() => areaId = v),
                  validator: (v) => v == null ? l10n.required : null,
                ),
                if (areaNotAllowed) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.orange.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.orange),
                    ),
                    child: Row(children: [
                      const Icon(Icons.warning_amber_rounded,
                          color: Colors.orange, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.areaNotAllowedWarning(selectedArea.name),
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ]),
                  ),
                ],
                const SizedBox(height: 12),
                if (_templates.isNotEmpty) ...[
                  DropdownButtonFormField<String>(
                    initialValue:
                        _templates.any((t) => t.templateId == shiftTemplateId)
                            ? shiftTemplateId
                            : '',
                    isExpanded: true,
                    decoration: InputDecoration(labelText: l10n.shiftTemplate),
                    items: [
                      for (final t in _templates)
                        DropdownMenuItem(
                            value: t.templateId,
                            child: Text(_templateLabel(t))),
                      DropdownMenuItem(
                          value: '', child: Text(l10n.customTimeOption)),
                    ],
                    onChanged: (v) => setState(() {
                      final t = _templates
                          .where((t) => t.templateId == v)
                          .firstOrNull;
                      if (t != null) {
                        _useTemplate(t);
                      } else {
                        shiftTemplateId = null;
                      }
                    }),
                  ),
                  const SizedBox(height: 12),
                ],
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          final t = await showTimePicker(
                            context: context,
                            initialTime: startTime,
                          );
                          if (t != null) {
                            setState(() {
                              startTime = t;
                              shiftTemplateId = null;
                            });
                          }
                        },
                        child: InputDecorator(
                          decoration:
                              InputDecoration(labelText: l10n.startTime),
                          child: Text(startTime.format(context)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          final t = await showTimePicker(
                            context: context,
                            initialTime: endTime,
                          );
                          if (t != null) {
                            setState(() {
                              endTime = t;
                              shiftTemplateId = null;
                            });
                          }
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
                Text(
                  l10n.overnightNote,
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
                if (_warning(l10n) case final w?) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.errorContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(children: [
                      Icon(Icons.warning_amber_rounded,
                          size: 20,
                          color:
                              Theme.of(context).colorScheme.onErrorContainer),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(w,
                            style: TextStyle(
                                fontSize: 12,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onErrorContainer)),
                      ),
                    ]),
                  ),
                ],
                const SizedBox(height: 12),
                TextFormField(
                  controller: notesController,
                  decoration: InputDecoration(labelText: l10n.notesOptional),
                  maxLines: 2,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(isEdit ? l10n.save : l10n.add),
        ),
      ],
    );
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final vm = ref.read(schedulerViewModelProvider.notifier);
    if (widget.assignment != null) {
      final updated = widget.assignment!.copyWith(
        employeeId: employeeId!,
        areaId: areaId!,
        startDateTime: _combine(widget.assignment!.scheduledDate, startTime),
        endDateTime:
            _combineEnd(widget.assignment!.scheduledDate, endTime, startTime),
        shiftTemplateId: shiftTemplateId,
        notes: notesController.text.isEmpty ? null : notesController.text,
      );
      await vm.updateAssignment(updated);
    } else {
      await vm.addAssignment(
        employeeId: employeeId!,
        areaId: areaId!,
        date: widget.initialDate,
        startTime: startTime,
        endTime: endTime,
        shiftTemplateId: shiftTemplateId,
        notes: notesController.text.isEmpty ? null : notesController.text,
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  DateTime _combine(DateTime date, TimeOfDay t) =>
      DateTime(date.year, date.month, date.day, t.hour, t.minute);

  DateTime _combineEnd(DateTime date, TimeOfDay end, TimeOfDay start) {
    var result =
        DateTime(date.year, date.month, date.day, end.hour, end.minute);
    if (result.isBefore(_combine(date, start)) ||
        result.isAtSameMomentAs(_combine(date, start))) {
      result = result.add(const Duration(days: 1));
    }
    return result;
  }
}
