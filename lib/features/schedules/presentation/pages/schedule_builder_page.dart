import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:reception_workforce_scheduler/core/constants/enums.dart';
import 'package:reception_workforce_scheduler/core/utils/date_time_utils.dart';
import 'package:reception_workforce_scheduler/core/utils/directional_icons.dart';
import 'package:reception_workforce_scheduler/features/employees/domain/entities/employee.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/entities/schedule_entities.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/dialogs/generation_report_dialog.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/providers/scheduler_providers.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/viewmodels/scheduler_view_model.dart';
import 'package:reception_workforce_scheduler/features/settings/domain/entities/system_settings.dart';
import 'package:reception_workforce_scheduler/features/shifts/domain/entities/shift_template.dart';
import 'package:reception_workforce_scheduler/features/staffing/domain/entities/staffing_requirement.dart';

const _kLabelWidth = 156.0;
const _kCellWidth = 168.0;
const _kGroupOrder = ['Morning', 'Evening', 'Night'];

/// One Shift+Area cell on one day. Times always come from the linked
/// shift template — never entered manually.
class _Slot {
  final String areaId;
  final String templateId;
  final ShiftTemplateEntity template;
  final DateTime day;
  int required = 0;
  final List<ScheduleAssignment> assignments = [];

  _Slot({
    required this.areaId,
    required this.templateId,
    required this.template,
    required this.day,
  });

  DateTime get start => DateTime(
        day.year,
        day.month,
        day.day,
        template.startMinute ~/ 60,
        template.startMinute % 60,
      );
  DateTime get end => start.add(Duration(minutes: template.durationMinutes));

  bool get hasRequirement => required > 0;

  bool matches(ScheduleAssignment a) {
    if (a.areaId != areaId) return false;
    if (!_sameDay(a.scheduledDate, day)) return false;
    if (a.shiftTemplateId == templateId) return true;
    final overlapStart =
        a.startDateTime.isAfter(start) ? a.startDateTime : start;
    final overlapEnd = a.endDateTime.isBefore(end) ? a.endDateTime : end;
    return overlapEnd.difference(overlapStart).inMinutes >= 30;
  }
}

class _ShiftAreaRow {
  final String group;
  final String areaId;
  final ShiftTemplateEntity template;
  final Map<String, _Slot> slotsByDay;
  final int defaultRequired;

  _ShiftAreaRow({
    required this.group,
    required this.areaId,
    required this.template,
    required this.slotsByDay,
    required this.defaultRequired,
  });
}

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String _dayKey(DateTime d) => '${d.year}-${d.month}-${d.day}';

/// Sunday … Saturday of the loaded ISO week (Mon–Sun), Sunday first.
List<DateTime> _daysSundayFirst(DateTime monday) {
  return [
    monday.add(const Duration(days: 6)),
    monday,
    monday.add(const Duration(days: 1)),
    monday.add(const Duration(days: 2)),
    monday.add(const Duration(days: 3)),
    monday.add(const Duration(days: 4)),
    monday.add(const Duration(days: 5)),
  ];
}

class ScheduleBuilderPage extends ConsumerWidget {
  const ScheduleBuilderPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(schedulerViewModelProvider);
    final l10n = AppLocalizations.of(context)!;
    final rows = _buildRows(state, ref);
    final weeklyHours = <String, double>{
      for (final e in state.employees)
        e.id: state.schedule?.getWeeklyHoursForEmployee(e.id) ?? 0,
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.builderTitle),
        actions: [
          IconButton(
            icon: Icon(DirectionalIcons.chevronBackward(context)),
            onPressed: () =>
                ref.read(schedulerViewModelProvider.notifier).changeWeek(-1),
          ),
          Center(
            child: Text(
              '${DateFormat('MMM d').format(state.weekStart)} - '
              '${DateFormat('MMM d').format(state.weekStart.add(const Duration(days: 6)))}',
              style: const TextStyle(fontSize: 13),
            ),
          ),
          IconButton(
            icon: Icon(DirectionalIcons.chevronForward(context)),
            onPressed: () =>
                ref.read(schedulerViewModelProvider.notifier).changeWeek(1),
          ),
          const SizedBox(width: 8),
          PopupMenuButton<String>(
            onSelected: (action) => _onMenu(context, ref, action, state),
            itemBuilder: (ctx) => [
              PopupMenuItem(value: 'autofill', child: Text(l10n.autoFill)),
              PopupMenuItem(value: 'copyprev', child: Text(l10n.copyPrevWeek)),
              PopupMenuItem(value: 'savetpl', child: Text(l10n.saveTemplate)),
              PopupMenuItem(value: 'applytpl', child: Text(l10n.applyTemplate)),
              PopupMenuItem(value: 'save', child: Text(l10n.saveDraft)),
              PopupMenuItem(value: 'publish', child: Text(l10n.publish)),
              PopupMenuItem(value: 'unpublish', child: Text(l10n.unpublish)),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : state.error != null
              ? Center(child: Text(l10n.errorPrefix(state.error!)))
              : state.schedule == null
                  ? const SizedBox.shrink()
                  : _buildBody(context, ref, state, rows, weeklyHours),
      persistentFooterButtons: [
        Row(mainAxisSize: MainAxisSize.min, children: [
          FilledButton.icon(
            icon: const Icon(Icons.auto_fix_high),
            label: Text(l10n.autoFill),
            style: FilledButton.styleFrom(backgroundColor: Colors.deepPurple),
            onPressed: () => _autoFill(context, ref),
          ),
          const SizedBox(width: 8),
          FilledButton.icon(
            icon: const Icon(Icons.save),
            label: Text(l10n.saveDraft),
            onPressed: () => _saveDraft(context, ref),
          ),
          const SizedBox(width: 8),
          FilledButton.tonalIcon(
            icon: const Icon(Icons.publish),
            label: Text(state.schedule?.status == ScheduleStatus.published
                ? l10n.unpublish
                : l10n.publish),
            onPressed: () {
              final notifier = ref.read(schedulerViewModelProvider.notifier);
              if (state.schedule?.status == ScheduleStatus.published) {
                notifier.unpublish();
              } else {
                notifier.publish();
              }
            },
          ),
        ]),
      ],
    );
  }

  // ------------------------------------------------------------- grid model

  List<_ShiftAreaRow> _buildRows(SchedulerState state, WidgetRef ref) {
    final resolved =
        resolveRequirements(state.staffingRequirements, state.shiftTemplates);
    final weekStart = DateTimeUtils.getStartOfWeek(state.weekStart);
    final days = _daysSundayFirst(weekStart);
    final viewModel = ref.read(schedulerViewModelProvider.notifier);

    final areaNames = {for (final a in state.areas) a.areaId: a.name};
    final areaOrder = {for (final a in state.areas) a.areaId: a.orderIndex};

    // Group requirements by (shiftGroup, areaId)
    final Map<String, Map<String, ShiftTemplateEntity>> shiftTemplates = {};
    final Map<String, Map<String, List<ResolvedRequirement>>> reqsByShiftArea = {};
    
    for (final r in resolved) {
      final template = state.shiftTemplates
          .where((t) => t.templateId == r.shiftTemplateId)
          .firstOrNull;
      if (template == null) continue;
      final group = viewModel.getShiftGroupLabel(template);
      
      shiftTemplates.putIfAbsent(group, () => {});
      shiftTemplates[group]![r.areaId] = template;
      
      reqsByShiftArea.putIfAbsent(group, () => {});
      reqsByShiftArea[group]!.putIfAbsent(r.areaId, () => []);
      reqsByShiftArea[group]![r.areaId]!.add(r);
    }

    final rows = <_ShiftAreaRow>[];

    for (final shift in _kGroupOrder) {
      if (!reqsByShiftArea.containsKey(shift)) continue;
      final _ = shiftTemplates[shift]!;
      final areaReqs = reqsByShiftArea[shift]!;
      
      // Sort areas by their orderIndex from the areas collection
      final sortedAreaIds = areaReqs.keys.toList()
        ..sort((a, b) => (areaOrder[a] ?? 0).compareTo(areaOrder[b] ?? 0));

      for (final areaId in sortedAreaIds) {
        final template = shiftTemplates[shift]![areaId]!;
        
        // Get default requirement count
        int defaultRequired = 0;
        for (final r in areaReqs[areaId]!) {
          defaultRequired += r.requiredCount;
        }

        final slotsByDay = <String, _Slot>{};

        for (final day in days) {
          var required = 0;
          for (final r in areaReqs[areaId]!) {
            if (r.dayOfWeek != 0 && r.dayOfWeek != day.weekday) continue;
            required += r.requiredCount;
          }

          final slot = _Slot(
            areaId: areaId,
            templateId: template.templateId,
            template: template,
            day: day,
          )..required = required;

          final seen = <String>{};
          for (final a in state.schedule?.assignments ?? const <ScheduleAssignment>[]) {
            if (slot.matches(a) && seen.add(a.id)) {
              slot.assignments.add(a);
            }
          }

          slotsByDay[_dayKey(day)] = slot;
        }

        rows.add(_ShiftAreaRow(
          group: shift,
          areaId: areaId,
          template: template,
          slotsByDay: slotsByDay,
          defaultRequired: defaultRequired,
        ));
      }
    }

    return rows;
  }

  // ------------------------------------------------------------- body

  Widget _buildBody(
    BuildContext context,
    WidgetRef ref,
    SchedulerState state,
    List<_ShiftAreaRow> rows,
    Map<String, double> weeklyHours,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final weekStart = DateTimeUtils.getStartOfWeek(state.weekStart);
    final days = _daysSundayFirst(weekStart);
    final areaNames = {for (final a in state.areas) a.areaId: a.name};
    final grouped = <String, List<_ShiftAreaRow>>{};
    for (final row in rows) {
      grouped.putIfAbsent(row.group, () => []).add(row);
    }
    final orderedGroups =
        _kGroupOrder.where((g) => grouped.containsKey(g)).toList();
    for (final g in grouped.keys) {
      if (!orderedGroups.contains(g)) orderedGroups.add(g);
    }

    final gridWidth = _kLabelWidth + (_kCellWidth * 7) + (7 * 6);

    return SingleChildScrollView(
      scrollDirection: Axis.vertical,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: gridWidth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _dayHeader(days, locale),
              if (rows.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(l10n.noRequirements),
                ),
              for (final group in orderedGroups) ...[
                _shiftGroupHeader(context, group, l10n, gridWidth),
                for (final row in grouped[group] ?? const <_ShiftAreaRow>[])
                  _areaRow(
                    context,
                    ref,
                    state,
                    row,
                    days,
                    weeklyHours,
                    areaNames,
                    l10n,
                  ),
                const SizedBox(height: 8),
              ],
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dayHeader(List<DateTime> days, String locale) {
    return Row(
      children: [
        const SizedBox(width: _kLabelWidth),
        for (final day in days)
          SizedBox(
            width: _kCellWidth,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              child: Column(
                children: [
                  Text(
                    DateFormat.EEEE(locale).format(day),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                  Text(
                    DateFormat.MMMd(locale).format(day),
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _shiftGroupHeader(
    BuildContext context,
    String group,
    AppLocalizations l10n,
    double width,
  ) {
    Color headerColor;
    switch (group) {
      case 'Morning':
        headerColor = Colors.orange.shade700;
        break;
      case 'Evening':
        headerColor = Colors.indigo.shade700;
        break;
      case 'Night':
        headerColor = Colors.deepPurple.shade700;
        break;
      default:
        headerColor = Colors.grey.shade700;
    }

    final label = group == 'Morning'
        ? l10n.morningShift
        : group == 'Evening'
            ? l10n.eveningShift
            : group == 'Night'
                ? l10n.nightShift
                : group;

    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      margin: const EdgeInsets.only(top: 8),
      decoration: BoxDecoration(
        color: headerColor.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: headerColor.withOpacity(0.4)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: headerColor,
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _areaRow(
    BuildContext context,
    WidgetRef ref,
    SchedulerState state,
    _ShiftAreaRow row,
    List<DateTime> days,
    Map<String, double> weeklyHours,
    Map<String, String> areaNames,
    AppLocalizations l10n,
  ) {
    final requiredCount = row.defaultRequired;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: _kLabelWidth,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      areaNames[row.areaId] ?? row.areaId,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                  ),
                  Text(
                    '($requiredCount)',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
          for (final day in days)
            _dayCell(
              context,
              ref,
              state,
              row.slotsByDay[_dayKey(day)]!,
              weeklyHours,
              l10n,
            ),
        ],
      ),
    );
  }

  // ----------------------------------------------------------- day cell

  Widget _dayCell(
    BuildContext context,
    WidgetRef ref,
    SchedulerState state,
    _Slot slot,
    Map<String, double> weeklyHours,
    AppLocalizations l10n,
  ) {
    final assigned = slot.assignments.length;
    final hasConflict = slot.assignments.any(
        (a) => (state.conflictsByAssignment[a.id] ?? const []).isNotEmpty);
    final color = _coverageColor(assigned, slot.required, hasConflict);
    final canAssign = slot.hasRequirement || slot.assignments.isNotEmpty;

    return Container(
      width: _kCellWidth,
      constraints: const BoxConstraints(minHeight: 108),
      margin: const EdgeInsets.all(3),
      padding: const EdgeInsets.fromLTRB(6, 4, 4, 6),
      decoration: BoxDecoration(
        color: canAssign ? color.withOpacity(0.08) : Colors.grey.shade100,
        border: Border.all(
          color: canAssign ? color : Colors.grey.shade300,
          width: 1,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Wrap(
        spacing: 4,
        runSpacing: 4,
        children: [
          for (final a in slot.assignments)
            _assignmentChip(context, ref, state, a),
          if (canAssign)
            InkWell(
              onTap: () => _showEmployeePicker(
                context,
                ref,
                state,
                slot,
                weeklyHours,
                l10n,
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey.shade400),
                ),
                child: const Icon(Icons.add, size: 16, color: Colors.grey),
              ),
            ),
        ],
      ),
    );
  }

  Color _coverageColor(int assigned, int required, bool hasConflict) {
    if (hasConflict) return Colors.deepOrange;
    if (required <= 0 && assigned == 0) return Colors.grey;
    if (assigned == required && required > 0) return Colors.green;
    if (assigned == 0) return Colors.red;
    return Colors.amber.shade700;
  }

  Widget _coverageDot(Color color) {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }

  String _windowLabel(ShiftTemplateEntity t) {
    String f(int m) {
      final n = ((m % 1440) + 1440) % 1440;
      return '${(n ~/ 60).toString().padLeft(2, '0')}:${(n % 60).toString().padLeft(2, '0')}';
    }

    return '${f(t.startMinute)} → ${f(t.startMinute + t.durationMinutes)}';
  }

  Widget _assignmentChip(
    BuildContext context,
    WidgetRef ref,
    SchedulerState state,
    ScheduleAssignment a,
  ) {
    final matches = state.employees.where((e) => e.id == a.employeeId).toList();
    final emp = matches.isNotEmpty ? matches.first : null;
    final conflicts = state.conflictsByAssignment[a.id] ?? const [];
    final hasConflict = conflicts.isNotEmpty;
    return InkWell(
      onTap: () => _assignmentMenu(context, ref, a),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        decoration: BoxDecoration(
          color: hasConflict ? Colors.deepOrange.withOpacity(0.15) : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
              color: hasConflict ? Colors.deepOrange : Colors.grey.shade400),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (hasConflict) ...[
            const Icon(Icons.warning_amber_rounded,
                size: 11, color: Colors.deepOrange),
            const SizedBox(width: 2),
          ],
          Text(
            emp?.fullName.split(' ').first ?? a.employeeId.substring(0, 6),
            style: const TextStyle(fontSize: 11),
          ),
        ]),
      ),
    );
  }

  // -------------------------------------------------------- employee picker

  void _showEmployeePicker(
    BuildContext context,
    WidgetRef ref,
    SchedulerState state,
    _Slot slot,
    Map<String, double> weeklyHours,
    AppLocalizations l10n,
  ) {
    final viewModel = ref.read(schedulerViewModelProvider.notifier);
    final assignedIds = slot.assignments.map((a) => a.employeeId).toSet();
    final areaMatch =
        state.areas.where((a) => a.areaId == slot.areaId).toList();
    final area = areaMatch.isNotEmpty ? areaMatch.first.name : slot.areaId;
    final allowOverride = state.settings?.allowScheduleOverride ?? true;
    final group = viewModel.getShiftGroupLabel(slot.template);

    final inSlot = <Employee>[];
    final suitable = <Employee>[];
    final blocked = <Employee>[];
    final overridable = <Employee>[];

    for (final e in state.employees) {
      if (assignedIds.contains(e.id)) {
        inSlot.add(e);
        continue;
      }
      final elsewhere = _assignmentElsewhere(viewModel, state, e.id, slot);
      final leave = viewModel.getLeaveRequestForEmployeeOnDay(e.id, slot.day);
      final allowed = viewModel.isEmployeeAllowedInArea(e.id, slot.areaId);
      final available =
          viewModel.isEmployeeAvailable(e.id, slot.start, slot.end);
      final conflict =
          viewModel.hasShiftConflict(e.id, slot.start, slot.end);
      final hours = weeklyHours[e.id] ?? 0;
      final settings = state.settings ?? _defaultSettings();
      final limit =
          e.maxWeeklyHours > 0 ? e.maxWeeklyHours : settings.maxWeeklyHours;
      final overloaded = hours >= limit - 0.01;

      if (elsewhere != null) {
        blocked.add(e);
      } else if (!available || conflict || overloaded) {
        if (allowOverride) {
          overridable.add(e);
        } else {
          blocked.add(e);
        }
      } else if (leave != null || !allowed) {
        if (allowOverride) {
          overridable.add(e);
        } else {
          blocked.add(e);
        }
      } else {
        suitable.add(e);
      }
    }

    int byHours(Employee a, Employee b) =>
        (weeklyHours[a.id] ?? 0).compareTo(weeklyHours[b.id] ?? 0);
    inSlot.sort(byHours);
    suitable.sort(byHours);
    overridable.sort(byHours);
    blocked.sort(byHours);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SizedBox(
        height: MediaQuery.of(context).size.height * 0.75,
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              Expanded(
                child: Text(
                  '$group → $area → ${DateFormat.EEEE(Localizations.localeOf(context).toString()).format(slot.day)}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(ctx),
                icon: const Icon(Icons.close),
              ),
            ]),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                if (inSlot.isNotEmpty) ...[
                  for (final e in inSlot)
                    _employeePickerTile(
                      context: context,
                      ref: ref,
                      state: state,
                      employee: e,
                      slot: slot,
                      weeklyHours: weeklyHours,
                      l10n: l10n,
                      viewModel: viewModel,
                      assignedIds: assignedIds,
                      allowOverride: allowOverride,
                      inThisSlot: true,
                    ),
                ],
                if (suitable.isNotEmpty) ...[
                  _sectionLabel(l10n.suitableEmployees),
                  for (final e in suitable)
                    _employeePickerTile(
                      context: context,
                      ref: ref,
                      state: state,
                      employee: e,
                      slot: slot,
                      weeklyHours: weeklyHours,
                      l10n: l10n,
                      viewModel: viewModel,
                      assignedIds: assignedIds,
                      allowOverride: allowOverride,
                    ),
                ],
                if (overridable.isNotEmpty) ...[
                  _sectionLabel(l10n.unsuitableEmployees,
                      color: Colors.orange.shade800),
                  for (final e in overridable)
                    _employeePickerTile(
                      context: context,
                      ref: ref,
                      state: state,
                      employee: e,
                      slot: slot,
                      weeklyHours: weeklyHours,
                      l10n: l10n,
                      viewModel: viewModel,
                      assignedIds: assignedIds,
                      allowOverride: allowOverride,
                      overridable: true,
                    ),
                ],
                if (blocked.isNotEmpty) ...[
                  _sectionLabel(l10n.unsuitableEmployees,
                      color: Colors.grey.shade600),
                  for (final e in blocked)
                    _employeePickerTile(
                      context: context,
                      ref: ref,
                      state: state,
                      employee: e,
                      slot: slot,
                      weeklyHours: weeklyHours,
                      l10n: l10n,
                      viewModel: viewModel,
                      assignedIds: assignedIds,
                      allowOverride: allowOverride,
                      disabled: true,
                    ),
                ],
                if (inSlot.isEmpty &&
                    suitable.isEmpty &&
                    overridable.isEmpty &&
                    blocked.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(l10n.noSuggestions, textAlign: TextAlign.center),
                  ),
              ],
            ),
          ),
        ]),
      ),
    );
  }

  Widget _sectionLabel(String text, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Text(
        text,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 13,
          color: color,
        ),
      ),
    );
  }

  ScheduleAssignment? _assignmentElsewhere(
    SchedulerViewModel viewModel,
    SchedulerState state,
    String employeeId,
    _Slot slot,
  ) {
    for (final a in viewModel.getEmployeeAssignmentsForDay(employeeId, slot.day)) {
      if (a.areaId == slot.areaId &&
          (a.shiftTemplateId == slot.templateId || slot.matches(a))) {
        continue;
      }
      return a;
    }
    return null;
  }

  String _elsewhereLabel(
    SchedulerState state,
    SchedulerViewModel viewModel,
    ScheduleAssignment other,
    AppLocalizations l10n,
  ) {
    final templates = state.shiftTemplates
        .where((t) => t.templateId == other.shiftTemplateId)
        .toList();
    final areas = state.areas.where((a) => a.areaId == other.areaId).toList();
    final shift = templates.isNotEmpty
        ? viewModel.getShiftGroupLabel(templates.first)
        : l10n.selectEmployee;
    final area = areas.isNotEmpty ? areas.first.name : other.areaId;
    return l10n.alreadyAssigned(shift, area);
  }

  Widget _employeePickerTile({
    required BuildContext context,
    required WidgetRef ref,
    required SchedulerState state,
    required Employee employee,
    required _Slot slot,
    required Map<String, double> weeklyHours,
    required AppLocalizations l10n,
    required SchedulerViewModel viewModel,
    required Set<String> assignedIds,
    required bool allowOverride,
    bool inThisSlot = false,
    bool overridable = false,
    bool disabled = false,
  }) {
    final hours = weeklyHours[employee.id] ?? 0;
    final settings = state.settings ?? _defaultSettings();
    final limit = employee.maxWeeklyHours > 0
        ? employee.maxWeeklyHours
        : settings.maxWeeklyHours;
    final allowed =
        viewModel.isEmployeeAllowedInArea(employee.id, slot.areaId);
    final leave =
        viewModel.getLeaveRequestForEmployeeOnDay(employee.id, slot.day);
    final available =
        viewModel.isEmployeeAvailable(employee.id, slot.start, slot.end);
    final conflict =
        viewModel.hasShiftConflict(employee.id, slot.start, slot.end);
    final elsewhere =
        _assignmentElsewhere(viewModel, state, employee.id, slot);
    final alreadyAssignedElsewhere = elsewhere != null;
    final canTap = !disabled && !alreadyAssignedElsewhere && !inThisSlot;

    return ListTile(
      dense: true,
      enabled: !disabled,
      leading: CircleAvatar(
        radius: 14,
        backgroundColor: disabled || alreadyAssignedElsewhere
            ? Colors.grey.shade300
            : allowed
                ? Colors.green.shade100
                : Colors.orange.shade100,
        child: Icon(
          disabled || alreadyAssignedElsewhere
              ? Icons.block
              : (allowed ? Icons.check : Icons.warning_amber),
          size: 14,
          color: disabled || alreadyAssignedElsewhere
              ? Colors.grey
              : (allowed ? Colors.green : Colors.orange),
        ),
      ),
      title: Text(
        employee.fullName,
        style: TextStyle(
          fontSize: 13,
          color: disabled ? Colors.grey : null,
          decoration:
              alreadyAssignedElsewhere ? TextDecoration.lineThrough : null,
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${l10n.weeklyHours}: ${hours.toStringAsFixed(1)}h / ${limit.toStringAsFixed(0)}h',
            style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
          ),
          Text(
            allowed ? l10n.allowedInArea : l10n.notAllowedInArea,
            style: TextStyle(
              fontSize: 11,
              color: allowed ? Colors.green.shade700 : Colors.orange.shade700,
            ),
          ),
          Text(
            '${l10n.availabilityStatus}: ${available ? l10n.available : l10n.unavailable}',
            style: TextStyle(
              fontSize: 11,
              color: available ? Colors.grey.shade700 : Colors.red,
            ),
          ),
          if (conflict)
            Text(l10n.reasonConflict,
                style: const TextStyle(fontSize: 11, color: Colors.red)),
          if (leave != null)
            Row(children: [
              const Icon(Icons.warning_amber, size: 12, color: Colors.orange),
              const SizedBox(width: 4),
              Text('⚠ ${l10n.leaveRequested}',
                  style: const TextStyle(fontSize: 11, color: Colors.orange)),
            ]),
          if (alreadyAssignedElsewhere)
            Text(
              _elsewhereLabel(state, viewModel, elsewhere, l10n),
              style: TextStyle(
                fontSize: 11,
                color: Colors.orange.shade700,
                fontStyle: FontStyle.italic,
              ),
            ),
        ],
      ),
      trailing: inThisSlot
          ? IconButton(
              icon: const Icon(Icons.remove_circle, color: Colors.red, size: 20),
              tooltip: l10n.removeEmployee,
              onPressed: () {
                Navigator.pop(context);
                ScheduleAssignment? existing;
                for (final a in slot.assignments) {
                  if (a.employeeId == employee.id) {
                    existing = a;
                    break;
                  }
                }
                if (existing != null) {
                  ref
                      .read(schedulerViewModelProvider.notifier)
                      .deleteAssignment(existing.id);
                }
              },
            )
          : alreadyAssignedElsewhere || disabled
              ? null
              : TextButton(
                  onPressed: canTap || (overridable && allowOverride)
                      ? () {
                          Navigator.pop(context);
                          _assignEmployee(context, ref, state, slot, employee.id);
                        }
                      : null,
                  child: Text(l10n.add),
                ),
      isThreeLine: true,
    );
  }

  // ---------------------------------------------------------- actions

  void _assignEmployee(
    BuildContext context,
    WidgetRef ref,
    SchedulerState state,
    _Slot slot,
    String employeeId,
  ) {
    final employees = state.employees.where((e) => e.id == employeeId).toList();
    if (employees.isEmpty) return;
    final employee = employees.first;
    if (!employee.isAllowedInArea(slot.areaId)) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(AppLocalizations.of(context)!
            .areaNotAllowedWarning(slot.areaId)),
        backgroundColor: Colors.orange,
      ));
    }
    ref.read(schedulerViewModelProvider.notifier).addAssignment(
          employeeId: employeeId,
          areaId: slot.areaId,
          date: slot.day,
          startTime: TimeOfDay.fromDateTime(slot.start),
          endTime: TimeOfDay.fromDateTime(slot.end),
          shiftTemplateId: slot.templateId,
        );
  }

  void _assignmentMenu(
      BuildContext context, WidgetRef ref, ScheduleAssignment a) {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Column(mainAxisSize: MainAxisSize.min, children: [
        ListTile(
          leading: const Icon(Icons.copy),
          title: Text(l10n.duplicate),
          onTap: () {
            Navigator.pop(ctx);
            ref.read(schedulerViewModelProvider.notifier).duplicateAssignment(a.id);
          },
        ),
        ListTile(
          leading: const Icon(Icons.delete, color: Colors.red),
          title: Text(l10n.delete, style: const TextStyle(color: Colors.red)),
          onTap: () {
            Navigator.pop(ctx);
            ref.read(schedulerViewModelProvider.notifier).deleteAssignment(a.id);
          },
        ),
      ]),
    );
  }

  void _onMenu(
    BuildContext context,
    WidgetRef ref,
    String action,
    SchedulerState state,
  ) {
    switch (action) {
      case 'autofill':
        _autoFill(context, ref);
        break;
      case 'copyprev':
        ref.read(schedulerViewModelProvider.notifier).copyPreviousWeek();
        break;
      case 'savetpl':
        _saveTemplate(context, ref);
        break;
      case 'applytpl':
        _applyTemplate(context, ref);
        break;
      case 'save':
        _saveDraft(context, ref);
        break;
      case 'publish':
        ref.read(schedulerViewModelProvider.notifier).publish();
        break;
      case 'unpublish':
        ref.read(schedulerViewModelProvider.notifier).unpublish();
        break;
    }
  }

  Future<void> _autoFill(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final state = ref.read(schedulerViewModelProvider);
    final result =
        await ref.read(schedulerViewModelProvider.notifier).generateSchedule();
    if (result == null) return;
    if (!context.mounted) return;
    final areaNames = {for (final a in state.areas) a.areaId: a.name};
    final employeeNames = {for (final e in state.employees) e.id: e.fullName};
    await showDialog(
      context: context,
      builder: (_) => GenerationReportDialog(
        result: result,
        areaNames: areaNames,
        employeeNames: employeeNames,
      ),
    );
    messenger.showSnackBar(SnackBar(
        content: Text(l10n.autoFillDone), backgroundColor: Colors.purple));
  }

  Future<void> _saveDraft(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    await ref.read(schedulerViewModelProvider.notifier).saveDraft();
    messenger.showSnackBar(SnackBar(content: Text(l10n.draftSaved)));
  }

  Future<void> _saveTemplate(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.saveTemplate),
        content: TextField(
            controller: controller,
            decoration: InputDecoration(labelText: l10n.templateName)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: Text(l10n.cancel)),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, controller.text.trim()),
              child: Text(l10n.save)),
        ],
      ),
    );
    if (name != null && name.isNotEmpty) {
      await ref.read(schedulerViewModelProvider.notifier).saveAsTemplate(name);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.templateSaved)));
      }
    }
  }

  Future<void> _applyTemplate(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final repository = ref.read(scheduleRepositoryProvider);
    final templates = await repository.getScheduleTemplates();
    if (!context.mounted) return;
    if (templates.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.noSavedTemplates)));
      return;
    }
    final selected = await showDialog<WeeklySchedule>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(l10n.chooseTemplate),
        children: templates
            .map((t) => SimpleDialogOption(
                  onPressed: () => Navigator.pop(ctx, t),
                  child: Text(
                      '${DateFormat('MMM d, yyyy').format(t.weekStartDate)} • ${t.assignments.length}'),
                ))
            .toList(),
      ),
    );
    if (selected != null) {
      await ref
          .read(schedulerViewModelProvider.notifier)
          .applyTemplate(selected);
    }
  }

  SystemSettings _defaultSettings() {
    return SystemSettings(
      settingsId: 'default',
      maxWeeklyHours: 48,
      minRestPeriodMinutes: 480,
      workingHoursStart: 480,
      workingHoursEnd: 1320,
      allowCustomSchedules: true,
      enableAttendanceTracking: false,
      timezone: 'UTC',
      weekStartDay: 1,
      updatedAt: DateTime.now(),
      updatedBy: '',
    );
  }
}
