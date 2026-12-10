import 'package:reception_workforce_scheduler/features/areas/domain/entities/reception_area.dart';
import 'package:reception_workforce_scheduler/features/employees/domain/entities/employee.dart';
import 'package:reception_workforce_scheduler/features/shifts/domain/entities/shift_template.dart';
import 'package:reception_workforce_scheduler/features/staffing/domain/entities/staffing_requirement.dart';

enum ReadinessType {
  brokenRules,
  areasWithoutRules,
  capacityShortfall,
  employeesWithoutPhone,
}

class ReadinessIssue {
  final ReadinessType type;

  /// Main number for the message (how many rules / areas / people).
  final int count;

  /// Second number (capacity hours for a shortfall).
  final int other;

  /// Where the manager fixes it.
  final String route;

  const ReadinessIssue(this.type, this.count, this.route, {this.other = 0});
}

/// Problems that do not stop a schedule from being built but make it worse
/// than it should be. Empty list = the setup is healthy.
List<ReadinessIssue> evaluateReadiness({
  required List<ReceptionArea> areas,
  required List<ShiftTemplateEntity> templates,
  required List<StaffingRequirementEntity> rules,
  required List<Employee> employees,
}) {
  final issues = <ReadinessIssue>[];
  final areaIds = {for (final a in areas) a.areaId};
  final byTemplate = {for (final t in templates) t.templateId: t};

  final broken = rules
      .where((r) =>
          !areaIds.contains(r.areaId) ||
          !byTemplate.containsKey(r.shiftTemplateId))
      .length;
  if (broken > 0) {
    issues.add(
        ReadinessIssue(ReadinessType.brokenRules, broken, '/admin/staffing'));
  }

  final ruledAreas = {for (final r in rules) r.areaId};
  final bare =
      areas.where((a) => a.isActive && !ruledAreas.contains(a.areaId)).length;
  if (bare > 0) {
    issues.add(ReadinessIssue(
        ReadinessType.areasWithoutRules, bare, '/admin/staffing'));
  }

  // Weekly demand (hours) of rules that can actually be scheduled, against
  // what the active team can work in a week.
  final activeAreas = {
    for (final a in areas.where((a) => a.isActive)) a.areaId
  };
  var demand = 0.0;
  for (final r in rules) {
    final t = byTemplate[r.shiftTemplateId];
    if (t == null || !t.isActive || !activeAreas.contains(r.areaId)) continue;
    final days = r.dayOfWeek == 0 ? 7 : 1;
    demand += r.requiredCount * days * (t.durationMinutes / 60);
  }
  final capacity = employees
      .where((e) => e.isActive)
      .fold<double>(0, (s, e) => s + e.maxWeeklyHours);
  if (demand > 0 && employees.isNotEmpty && demand > capacity) {
    issues.add(ReadinessIssue(
        ReadinessType.capacityShortfall, demand.ceil(), '/admin/employees',
        other: capacity.floor()));
  }

  final noPhone =
      employees.where((e) => e.isActive && e.phone.trim().isEmpty).length;
  if (noPhone > 0) {
    issues.add(ReadinessIssue(
        ReadinessType.employeesWithoutPhone, noPhone, '/admin/employees'));
  }
  return issues;
}
