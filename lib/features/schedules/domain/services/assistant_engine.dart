import 'package:uuid/uuid.dart';
import 'package:reception_workforce_scheduler/core/constants/enums.dart';
import 'package:reception_workforce_scheduler/core/utils/date_time_utils.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/entities/schedule_entities.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/services/conflict_detector.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/services/coverage_calculator.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/services/schedule_generator.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/services/scheduling_assistant_commands.dart';
import 'package:reception_workforce_scheduler/features/settings/domain/entities/system_settings.dart';
import 'package:reception_workforce_scheduler/features/employees/domain/entities/employee.dart';
import 'package:reception_workforce_scheduler/features/areas/domain/entities/reception_area.dart';
import 'package:reception_workforce_scheduler/features/availability/domain/entities/availability_block.dart';
import 'package:reception_workforce_scheduler/features/leaves/domain/entities/leave_request.dart';
import 'package:reception_workforce_scheduler/features/shifts/domain/entities/shift_template.dart';
import 'package:reception_workforce_scheduler/features/staffing/domain/entities/staffing_requirement.dart';

/// Executes structured AI commands on an IN-MEMORY COPY of the schedule,
/// then validates the result with the ConflictDetector and CoverageCalculator.
/// It never writes to Firestore - the returned proposal must be approved by
/// the admin before it is applied through the normal scheduler path.
class AssistantEngine {
  final SystemSettings settings;
  final List<Employee> employees;
  final List<ReceptionArea> areas;
  final List<StaffingRequirementEntity> requirements;
  final List<ShiftTemplateEntity> shiftTemplates;
  final List<AvailabilityBlock> availabilities;
  final List<LeaveRequest> leaves;
  final WeeklySchedule baseSchedule;
  final String currentUserId;

  const AssistantEngine({
    required this.settings,
    required this.employees,
    required this.areas,
    required this.requirements,
    this.shiftTemplates = const [],
    this.availabilities = const [],
    this.leaves = const [],
    required this.baseSchedule,
    required this.currentUserId,
  });

  AssistantProposal execute(List<SchedulingCommand> commands,
      {bool arabic = false}) {
    String say(String ar, String en) => arabic ? ar : en;
    String day(DateTime d) => dayLabel(d, arabic);
    String names(Iterable<Employee> list) =>
        list.map((e) => e.fullName).join(arabic ? '، ' : ', ');
    var assignments = baseSchedule.assignments.map((a) => _clone(a)).toList();
    final added = <ScheduleAssignment>[];
    final removed = <ScheduleAssignment>[];
    final modified = <(ScheduleAssignment, ScheduleAssignment)>[];
    final explanations = <String>[];

    for (final command in commands) {
      switch (command) {
        case SetDayOffCommand c:
          final dayOff = assignments
              .where((a) =>
                  a.employeeId == c.employeeId &&
                  _sameDay(a.scheduledDate, c.date))
              .toList();
          removed.addAll(dayOff);
          assignments = assignments
              .where((a) => !(a.employeeId == c.employeeId &&
                  _sameDay(a.scheduledDate, c.date)))
              .toList();
          explanations.add(dayOff.isEmpty
              ? say('${c.employeeName} مش متسجل يوم ${day(c.date)} أصلاً.',
                  '${c.employeeName} has no shift on ${day(c.date)}.')
              : say(
                  'اتشال ${dayOff.length} وردية لـ${c.employeeName} يوم ${day(c.date)}.',
                  '${dayOff.length} shift(s) removed for ${c.employeeName} on ${day(c.date)}.'));

        case RemoveFromWeekCommand c:
          final gone =
              assignments.where((a) => a.employeeId == c.employeeId).toList();
          removed.addAll(gone);
          assignments =
              assignments.where((a) => a.employeeId != c.employeeId).toList();
          explanations.add(gone.isEmpty
              ? say('${c.employeeName} مش في الجدول الأسبوع ده.',
                  '${c.employeeName} has no shifts this week.')
              : say(
                  'اتشال ${gone.length} وردية لـ${c.employeeName} من الأسبوع.',
                  '${gone.length} shift(s) removed for ${c.employeeName}.'));

        case SwapEmployeesCommand c:
          var swapped = 0;
          for (var i = 0; i < assignments.length; i++) {
            final a = assignments[i];
            if (c.date != null && !_sameDay(a.scheduledDate, c.date!)) continue;
            final String? other = a.employeeId == c.firstId
                ? c.secondId
                : a.employeeId == c.secondId
                    ? c.firstId
                    : null;
            if (other == null) continue;
            final updated = a.copyWith(employeeId: other);
            modified.add((a, updated));
            assignments[i] = updated;
            swapped++;
          }
          explanations.add(swapped == 0
              ? say(
                  'مفيش ورديات لـ${c.firstName} أو ${c.secondName} في الوقت ده.',
                  'Neither ${c.firstName} nor ${c.secondName} has a shift then.')
              : say(
                  'اتبدّل $swapped وردية بين ${c.firstName} و${c.secondName}.',
                  '$swapped shift(s) swapped between ${c.firstName} and ${c.secondName}.'));

        case ClearShiftsCommand c:
          final gone = assignments
              .where(
                  (a) => c.date == null || _sameDay(a.scheduledDate, c.date!))
              .toList();
          removed.addAll(gone);
          final ids = {for (final a in gone) a.id};
          assignments = assignments.where((a) => !ids.contains(a.id)).toList();
          explanations.add(c.date == null
              ? say('اتشال كل ورديات الأسبوع (${gone.length}).',
                  'All ${gone.length} shift(s) this week removed.')
              : say('اتشال ${gone.length} وردية يوم ${day(c.date!)}.',
                  '${gone.length} shift(s) removed on ${day(c.date!)}.'));

        case FillGapsCommand _:
          final result = ScheduleGenerator(
            settings: settings,
            employees: employees,
            areas: areas,
            requirements: requirements,
            shiftTemplates: shiftTemplates,
            availabilities: availabilities,
            leaves: leaves,
            fixedAssignments: assignments,
            weekStart: DateTimeUtils.getStartOfWeek(baseSchedule.weekStartDate),
            createdBy: currentUserId,
          ).generate();
          final have = {for (final a in assignments) a.id};
          final fresh = result.draft.assignments
              .where((a) => !have.contains(a.id))
              .toList();
          added.addAll(fresh);
          assignments = [...assignments, ...fresh];
          explanations.add(fresh.isEmpty
              ? say('مفيش حد متاح يكمّل النقص (أو مفيش نقص أصلاً).',
                  'Nobody available to fill the gaps (or there are none).')
              : say('اتضاف ${fresh.length} وردية في الأماكن الناقصة.',
                  '${fresh.length} shift(s) added where coverage was short.'));

        case MoveAssignmentAreaCommand c:
          var movedCount = 0;
          for (var i = 0; i < assignments.length; i++) {
            final a = assignments[i];
            if (a.employeeId == c.employeeId &&
                _sameDay(a.scheduledDate, c.date) &&
                (c.fromAreaId == null || a.areaId == c.fromAreaId)) {
              final updated = a.copyWith(areaId: c.newAreaId);
              modified.add((a, updated));
              assignments[i] = updated;
              movedCount++;
            }
          }
          explanations.add(movedCount == 0
              ? say(
                  '${c.employeeName} مش متسجل يوم ${day(c.date)}، فمفيش حاجة تتنقل.',
                  'No shift found for ${c.employeeName} on ${day(c.date)}.')
              : say(
                  '${c.employeeName} اتنقل لـ${c.newAreaName} يوم ${day(c.date)}.',
                  '${c.employeeName} moved to ${c.newAreaName} on ${day(c.date)}.'));

        case AddCoverageCommand c:
          final picked = _pickForCoverage(c, assignments);
          for (final emp in picked) {
            final start = DateTime(c.date.year, c.date.month, c.date.day,
                c.startMinute ~/ 60, c.startMinute % 60);
            var end = DateTime(c.date.year, c.date.month, c.date.day,
                c.endMinute ~/ 60, c.endMinute % 60);
            if (!end.isAfter(start)) end = end.add(const Duration(days: 1));
            final newAssignment = ScheduleAssignment(
              id: const Uuid().v4(),
              employeeId: emp.id,
              areaId: c.areaId,
              scheduledDate: DateTime(c.date.year, c.date.month, c.date.day),
              startDateTime: start,
              endDateTime: end,
              status: AssignmentStatus.draft,
              createdBy: currentUserId,
              updatedBy: currentUserId,
              notes: say('اتضاف من المساعد', 'Added via assistant'),
            );
            assignments.add(newAssignment);
            added.add(newAssignment);
          }
          explanations.add(picked.isEmpty
              ? say('مفيش حد فاضي ومسموحله يشتغل في الوقت ده.',
                  'No eligible employee is free for that time.')
              : picked.length < c.count
                  ? say(
                      'لقيت ${picked.length} بس من ${c.count}: ${names(picked)}.',
                      'Found only ${picked.length} of ${c.count}: ${names(picked)}.')
                  : say('اتضاف: ${names(picked)}.',
                      '${names(picked)} assigned for extra coverage.'));

        case RestrictNightShiftsCommand c:
          final before = assignments.length;
          removed.addAll(assignments.where((a) =>
              a.employeeId == c.employeeId &&
              (a.isOvernight || a.startDateTime.hour >= 21)));
          assignments = assignments
              .where((a) => !(a.employeeId == c.employeeId &&
                  (a.isOvernight || a.startDateTime.hour >= 21)))
              .toList();
          explanations.add(before == assignments.length
              ? say('${c.employeeName} مش عنده ورديات ليل الأسبوع ده.',
                  '${c.employeeName} has no night shifts this week.')
              : say(
                  'اتشال ${before - assignments.length} وردية ليل من ${c.employeeName}.',
                  '${before - assignments.length} night shift(s) removed for ${c.employeeName}.'));

        case GenerateBestScheduleCommand c:
          final generator = ScheduleGenerator(
            settings: settings,
            employees: employees,
            areas: areas,
            requirements: requirements,
            shiftTemplates: shiftTemplates,
            availabilities: availabilities,
            leaves: leaves,
            fixedAssignments: const [],
            weekStart: DateTimeUtils.getStartOfWeek(c.weekStart),
            createdBy: currentUserId,
          );
          final result = generator.generate();
          removed.addAll(assignments);
          added.addAll(result.draft.assignments);
          assignments = List.from(result.draft.assignments);
          final pct =
              result.coverageReport.coveragePercentage.toStringAsFixed(0);
          explanations.add(say(
              'اتبنى الأسبوع من الصفر: ${result.draft.assignments.length} وردية، التغطية $pct%.',
              'Week rebuilt from zero: ${result.draft.assignments.length} shifts, coverage $pct%.'));
      }
    }

    // ---- Validation with the SAME engines the scheduler uses ----
    final detector = ConflictDetector(
      settings: settings,
      areas: areas,
      employees: employees,
      availabilities: availabilities,
      leaves: leaves,
      staffingRequirements: requirements,
      shiftTemplates: shiftTemplates,
    );
    final conflictsMap = detector.validateSchedule(assignments);
    final conflicts = <ScheduleConflict>{};
    for (final c in conflictsMap.values) {
      conflicts.addAll(c);
    }
    final staffingConflicts = detector.detectStaffingGaps(assignments);
    final coverage = const CoverageCalculator().calculateForWeek(
      weekStart: DateTimeUtils.getStartOfWeek(baseSchedule.weekStartDate),
      assignments: assignments,
      requirements: resolveRequirements(requirements, shiftTemplates),
    );

    final proposedDraft = baseSchedule.copyWith(assignments: assignments);

    return AssistantProposal(
      commands: commands,
      proposedDraft: proposedDraft,
      added: added,
      removed: removed,
      modified: modified,
      conflicts: conflicts.toList(),
      staffingConflicts: staffingConflicts,
      coverage: coverage,
      explanations: explanations,
      isFullyValid: conflicts
              .where((c) => c.severity == ConflictSeverity.error)
              .isEmpty &&
          staffingConflicts.isEmpty,
    );
  }

  /// Chooses eligible employees for extra coverage using the generator's own
  /// scoring so fairness and hard rules are respected.
  List<Employee> _pickForCoverage(
      AddCoverageCommand c, List<ScheduleAssignment> working) {
    final generator = ScheduleGenerator(
      settings: settings,
      employees: employees,
      areas: areas,
      requirements: requirements,
      shiftTemplates: shiftTemplates,
      availabilities: availabilities,
      leaves: leaves,
      weekStart: baseSchedule.weekStartDate,
      createdBy: currentUserId,
    );

    final start = DateTime(c.date.year, c.date.month, c.date.day,
        c.startMinute ~/ 60, c.startMinute % 60);
    var end = DateTime(c.date.year, c.date.month, c.date.day, c.endMinute ~/ 60,
        c.endMinute % 60);
    if (!end.isAfter(start)) end = end.add(const Duration(days: 1));

    final scored = <(double, Employee)>[];
    for (final e in employees) {
      // Skip anyone already working during the window.
      final busy = working.any((a) =>
          a.employeeId == e.id &&
          a.startDateTime.isBefore(end) &&
          start.isBefore(a.endDateTime));
      if (busy) continue;
      final score =
          generator.scoreCandidateForWindow(e, start, end, c.areaId, working);
      if (score != null) scored.add((score, e));
    }
    scored.sort((x, y) => x.$1.compareTo(y.$1));
    return scored.take(c.count).map((s) => s.$2).toList();
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  ScheduleAssignment _clone(ScheduleAssignment a) => ScheduleAssignment(
        id: a.id,
        employeeId: a.employeeId,
        areaId: a.areaId,
        scheduledDate: a.scheduledDate,
        startDateTime: a.startDateTime,
        endDateTime: a.endDateTime,
        shiftTemplateId: a.shiftTemplateId,
        status: a.status,
        notes: a.notes,
        createdBy: a.createdBy,
        updatedBy: currentUserId,
        createdAt: a.createdAt,
        updatedAt: a.updatedAt,
      );
}

class AssistantProposal {
  final List<SchedulingCommand> commands;
  final WeeklySchedule proposedDraft;
  final List<ScheduleAssignment> added;
  final List<ScheduleAssignment> removed;
  final List<(ScheduleAssignment, ScheduleAssignment)> modified;
  final List<ScheduleConflict> conflicts;
  final List<ScheduleConflict> staffingConflicts;
  final WeekCoverageResult coverage;
  final List<String> explanations;
  final bool isFullyValid;

  const AssistantProposal({
    required this.commands,
    required this.proposedDraft,
    required this.added,
    required this.removed,
    required this.modified,
    required this.conflicts,
    required this.staffingConflicts,
    required this.coverage,
    required this.explanations,
    required this.isFullyValid,
  });
}
