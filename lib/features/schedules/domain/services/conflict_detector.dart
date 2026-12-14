import 'package:reception_workforce_scheduler/features/schedules/domain/services/work_rules.dart';
import 'package:uuid/uuid.dart';
import 'package:reception_workforce_scheduler/core/constants/enums.dart';
import 'package:reception_workforce_scheduler/core/utils/date_time_utils.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/entities/schedule_entities.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/services/coverage_calculator.dart';
import 'package:reception_workforce_scheduler/features/employees/domain/entities/employee.dart';
import 'package:reception_workforce_scheduler/features/areas/domain/entities/reception_area.dart';
import 'package:reception_workforce_scheduler/features/shifts/domain/entities/shift_template.dart';
import 'package:reception_workforce_scheduler/features/availability/domain/entities/availability_block.dart';
import 'package:reception_workforce_scheduler/features/leaves/domain/entities/leave_request.dart';
import 'package:reception_workforce_scheduler/features/staffing/domain/entities/staffing_requirement.dart';
import 'package:reception_workforce_scheduler/features/settings/domain/entities/system_settings.dart';

class ScheduleConflict {
  final String id;
  final ConflictType type;
  final ConflictSeverity severity;
  final String? employeeId;
  final String? areaId;
  final String? assignmentId1;
  final String? assignmentId2;

  /// English text, for logs and tests. Screens show [conflictText] instead.
  final String message;

  /// The values the message is built from (names, hours, counts, date), so
  /// each language can word it in full.
  final Map<String, Object> args;
  final bool isOverrideAllowed;

  ScheduleConflict({
    required this.id,
    required this.type,
    required this.severity,
    this.employeeId,
    this.areaId,
    this.assignmentId1,
    this.assignmentId2,
    required this.message,
    this.args = const {},
    this.isOverrideAllowed = true,
  });
}

class ConflictDetector {
  final SystemSettings settings;
  final List<ReceptionArea> areas;
  final List<Employee> employees;
  final List<AvailabilityBlock> availabilities;
  final List<LeaveRequest> leaves;
  final List<StaffingRequirementEntity> staffingRequirements;
  final List<ShiftTemplateEntity> shiftTemplates;

  ConflictDetector({
    required this.settings,
    required this.areas,
    required this.employees,
    required this.availabilities,
    required this.leaves,
    required this.staffingRequirements,
    this.shiftTemplates = const [],
  });

  ReceptionArea? _getArea(String areaId) =>
      areas.where((a) => a.areaId == areaId).firstOrNull;

  Employee? _getEmployee(String employeeId) =>
      employees.where((e) => e.id == employeeId).firstOrNull;

  List<ScheduleConflict> detectAssignmentConflicts(
    ScheduleAssignment assignment,
    List<ScheduleAssignment> existing,
  ) {
    final conflicts = <ScheduleConflict>[];
    final others = existing.where((a) => a.id != assignment.id).toList();

    conflicts.addAll(_detectEmployeeTimeOverlap(assignment, others));
    // NOTE: multiple employees may legitimately share an area simultaneously
    // (configurable staffing counts), so same-area overlap is NOT a conflict.
    conflicts.addAll(_detectMaxHoursViolation(assignment, others));
    conflicts.addAll(_detectAvailabilityConflict(assignment));
    conflicts.addAll(_detectLeaveConflict(assignment));
    conflicts.addAll(_detectInactiveArea(assignment));
    conflicts.addAll(_detectNotQualifiedArea(assignment));
    conflicts.addAll(_detectConsecutiveDays(assignment, others));
    conflicts.addAll(_detectDayOff(assignment));
    conflicts.addAll(_detectWorkRules(assignment, others));

    return conflicts;
  }

  /// No 16-hour doubles and enough rest between shifts (see Settings).
  List<ScheduleConflict> _detectWorkRules(
      ScheduleAssignment a, List<ScheduleAssignment> others) {
    final issue = checkWorkRules(
      start: a.startDateTime,
      end: a.endDateTime,
      others: others.where((o) => o.employeeId == a.employeeId),
      settings: settings,
    );
    if (issue == null) return const [];
    final tooLong = issue.kind == WorkRuleKind.tooLong;
    return [
      ScheduleConflict(
        id: const Uuid().v4(),
        type: tooLong
            ? ConflictType.dailyHoursExceeded
            : ConflictType.restTooShort,
        severity: ConflictSeverity.error,
        employeeId: a.employeeId,
        assignmentId1: a.id,
        message: tooLong
            ? 'Works ${issue.hours.toStringAsFixed(1)} h in a row, the limit is ${issue.limit.toStringAsFixed(0)} h'
            : 'Only ${issue.hours.toStringAsFixed(1)} h of rest, at least ${issue.limit.toStringAsFixed(0)} h needed',
        args: {
          'hours': issue.hours,
          'limit': issue.limit,
          'date': a.scheduledDate
        },
      ),
    ];
  }

  Map<String, List<ScheduleConflict>> validateSchedule(
    List<ScheduleAssignment> assignments,
  ) {
    final result = <String, List<ScheduleConflict>>{};
    for (final assignment in assignments) {
      result[assignment.id] =
          detectAssignmentConflicts(assignment, assignments);
    }
    return result;
  }

  List<ScheduleConflict> detectStaffingGaps(
    List<ScheduleAssignment> assignments,
  ) {
    final conflicts = <ScheduleConflict>[];
    if (assignments.isEmpty || staffingRequirements.isEmpty) {
      return conflicts;
    }
    final resolved = resolveRequirements(staffingRequirements, shiftTemplates);
    if (resolved.isEmpty) {
      return conflicts;
    }
    const calculator = CoverageCalculator();
    final weekStart = DateTimeUtils.getStartOfWeek(assignments
        .map((a) => a.scheduledDate)
        .reduce((a, b) => a.isBefore(b) ? a : b));
    final week = calculator.calculateForWeek(
      weekStart: weekStart,
      assignments: assignments,
      requirements: resolved,
    );
    for (final day in week.days) {
      for (final interval in day.intervals) {
        if (interval.missingCount > 0) {
          final dateLabel =
              '${day.date.year}-${day.date.month.toString().padLeft(2, '0')}-${day.date.day.toString().padLeft(2, '0')}';
          conflicts.add(ScheduleConflict(
            id: const Uuid().v4(),
            type: ConflictType.staffingNotSatisfied,
            severity: ConflictSeverity.warning,
            areaId: interval.areaId,
            message:
                'Staffing shortage on $dateLabel in area "${_getArea(interval.areaId)?.name ?? interval.areaId}" (${interval.scheduledCount}/${interval.requiredCount} covered)',
            args: {
              'date': day.date,
              'area': _getArea(interval.areaId)?.name ?? interval.areaId,
              'have': interval.scheduledCount,
              'need': interval.requiredCount,
            },
            isOverrideAllowed: true,
          ));
        }
      }
    }
    return conflicts;
  }

  List<ScheduleConflict> _detectEmployeeTimeOverlap(
    ScheduleAssignment newAssignment,
    List<ScheduleAssignment> existing,
  ) {
    final conflicts = <ScheduleConflict>[];
    final overlapping = existing.where(
      (a) =>
          a.employeeId == newAssignment.employeeId &&
          newAssignment.overlapsWith(a),
    );
    for (final existing in overlapping) {
      conflicts.add(ScheduleConflict(
        id: const Uuid().v4(),
        type: ConflictType.employeeTimeOverlap,
        severity: ConflictSeverity.error,
        employeeId: newAssignment.employeeId,
        assignmentId1: newAssignment.id,
        assignmentId2: existing.id,
        message: 'Employee already scheduled during this time',
        args: {'date': newAssignment.scheduledDate},
      ));
    }
    return conflicts;
  }

  List<ScheduleConflict> _detectMaxHoursViolation(
    ScheduleAssignment newAssignment,
    List<ScheduleAssignment> existing,
  ) {
    final conflicts = <ScheduleConflict>[];
    final weekStart = DateTimeUtils.getStartOfWeek(newAssignment.scheduledDate);
    final employeeAssignments = existing.where(
      (a) =>
          a.employeeId == newAssignment.employeeId &&
          a.scheduledDate
              .isAfter(weekStart.subtract(const Duration(days: 1))) &&
          a.scheduledDate.isBefore(weekStart.add(const Duration(days: 7))),
    );
    final totalHours = employeeAssignments.fold<double>(
            0, (sum, a) => sum + a.duration.inMinutes / 60.0) +
        newAssignment.duration.inMinutes / 60.0;

    final employee = _getEmployee(newAssignment.employeeId);
    final limit = (employee != null && employee.maxWeeklyHours > 0)
        ? employee.maxWeeklyHours
        : settings.maxWeeklyHours;
    final overtime = settings.maxOvertimeHoursPerWeek;

    if (totalHours > limit + overtime + 0.001) {
      conflicts.add(ScheduleConflict(
        id: const Uuid().v4(),
        type: ConflictType.maxHoursExceeded,
        severity: ConflictSeverity.error,
        employeeId: newAssignment.employeeId,
        assignmentId1: newAssignment.id,
        message:
            'Exceeds maximum weekly hours (${totalHours.toStringAsFixed(1)} > ${(limit + overtime).toStringAsFixed(1)})',
        args: {'hours': totalHours, 'limit': limit + overtime, 'over': false},
      ));
    } else if (totalHours > limit + 0.001) {
      // Inside the configured overtime allowance: warn, do not block.
      conflicts.add(ScheduleConflict(
        id: const Uuid().v4(),
        type: ConflictType.maxHoursExceeded,
        severity: ConflictSeverity.warning,
        employeeId: newAssignment.employeeId,
        assignmentId1: newAssignment.id,
        message:
            'Overtime: ${totalHours.toStringAsFixed(1)} h > ${limit.toStringAsFixed(1)} h regular limit',
        args: {'hours': totalHours, 'limit': limit, 'over': true},
      ));
    }
    return conflicts;
  }

  List<ScheduleConflict> _detectAvailabilityConflict(
    ScheduleAssignment newAssignment,
  ) {
    final conflicts = <ScheduleConflict>[];
    final employeeUnavailable = availabilities.where(
      (a) =>
          a.employeeId == newAssignment.employeeId &&
          a.isAvailable == false &&
          a.overlaps(newAssignment.startDateTime, newAssignment.endDateTime),
    );
    if (employeeUnavailable.isNotEmpty) {
      conflicts.add(ScheduleConflict(
        id: const Uuid().v4(),
        type: ConflictType.availabilityConflict,
        severity: ConflictSeverity.error,
        employeeId: newAssignment.employeeId,
        assignmentId1: newAssignment.id,
        message: 'Employee marked unavailable during this time',
      ));
    }
    return conflicts;
  }

  List<ScheduleConflict> _detectLeaveConflict(
    ScheduleAssignment newAssignment,
  ) {
    final conflicts = <ScheduleConflict>[];
    final overlappingLeaves = leaves.where(
      (l) =>
          l.employeeId == newAssignment.employeeId &&
          l.status == LeaveStatus.approved &&
          // Any overlap counts, not only full containment.
          newAssignment.startDateTime.isBefore(l.endDateTime) &&
          l.startDateTime.isBefore(newAssignment.endDateTime),
    );
    if (overlappingLeaves.isNotEmpty) {
      conflicts.add(ScheduleConflict(
        id: const Uuid().v4(),
        type: ConflictType.leaveConflict,
        severity: ConflictSeverity.error,
        employeeId: newAssignment.employeeId,
        assignmentId1: newAssignment.id,
        message: 'Employee has approved leave during this time',
      ));
    }
    return conflicts;
  }

  List<ScheduleConflict> _detectConsecutiveDays(
    ScheduleAssignment newAssignment,
    List<ScheduleAssignment> existing,
  ) {
    final limit = settings.maxConsecutiveWorkingDays;
    if (limit <= 0) return [];

    final dates = <DateTime>{
      DateTime(
        newAssignment.scheduledDate.year,
        newAssignment.scheduledDate.month,
        newAssignment.scheduledDate.day,
      ),
      ...existing
          .where((a) => a.employeeId == newAssignment.employeeId)
          .map((a) => DateTime(
                a.scheduledDate.year,
                a.scheduledDate.month,
                a.scheduledDate.day,
              )),
    }.toList()
      ..sort();

    // Walk backwards from the assignment date to measure the streak length.
    var streak = 1;
    final target = DateTime(
      newAssignment.scheduledDate.year,
      newAssignment.scheduledDate.month,
      newAssignment.scheduledDate.day,
    );
    var cursor = target;
    final dateSet = dates.toSet();
    while (dateSet.contains(cursor.subtract(const Duration(days: 1)))) {
      cursor = cursor.subtract(const Duration(days: 1));
      streak++;
    }
    // ...and forward: this day may bridge two existing runs.
    cursor = target;
    while (dateSet.contains(cursor.add(const Duration(days: 1)))) {
      cursor = cursor.add(const Duration(days: 1));
      streak++;
    }

    if (streak > limit) {
      return [
        ScheduleConflict(
          id: const Uuid().v4(),
          type: ConflictType.consecutiveDaysExceeded,
          severity: ConflictSeverity.warning,
          employeeId: newAssignment.employeeId,
          assignmentId1: newAssignment.id,
          message:
              'Employee works $streak consecutive days (max $limit allowed)',
          args: {'days': streak, 'limit': limit},
        )
      ];
    }
    return [];
  }

  List<ScheduleConflict> _detectInactiveArea(
    ScheduleAssignment newAssignment,
  ) {
    final area = _getArea(newAssignment.areaId);
    if (area != null && !area.isActive) {
      return [
        ScheduleConflict(
          id: const Uuid().v4(),
          type: ConflictType.inactiveArea,
          severity: ConflictSeverity.error,
          areaId: newAssignment.areaId,
          assignmentId1: newAssignment.id,
          message: 'Area "${area.name}" is inactive',
          args: {'area': area.name},
        )
      ];
    }
    return [];
  }

  List<ScheduleConflict> _detectDayOff(ScheduleAssignment a) {
    final employee = _getEmployee(a.employeeId);
    if (employee == null || !employee.isDayOff(a.scheduledDate)) return [];
    return [
      ScheduleConflict(
        id: const Uuid().v4(),
        type: ConflictType.workingOnDayOff,
        severity: ConflictSeverity.warning,
        employeeId: a.employeeId,
        areaId: a.areaId,
        assignmentId1: a.id,
        message: 'Working on a weekly day off',
        args: {'date': a.scheduledDate},
      )
    ];
  }

  List<ScheduleConflict> _detectNotQualifiedArea(
    ScheduleAssignment newAssignment,
  ) {
    final employee = _getEmployee(newAssignment.employeeId);
    if (employee != null && !employee.isAllowedInArea(newAssignment.areaId)) {
      final area = _getArea(newAssignment.areaId);
      return [
        ScheduleConflict(
          id: const Uuid().v4(),
          type: ConflictType.notQualifiedArea,
          severity: ConflictSeverity.warning,
          employeeId: newAssignment.employeeId,
          areaId: newAssignment.areaId,
          assignmentId1: newAssignment.id,
          message:
              'Employee not qualified/allowed for area "${area?.name ?? newAssignment.areaId}"',
          args: {'area': area?.name ?? newAssignment.areaId},
        )
      ];
    }
    return [];
  }
}
