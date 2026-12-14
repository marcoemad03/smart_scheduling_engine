import 'package:reception_workforce_scheduler/features/schedules/domain/services/work_rules.dart';
import 'package:uuid/uuid.dart';
import 'package:reception_workforce_scheduler/core/constants/enums.dart';
import 'package:reception_workforce_scheduler/core/utils/date_time_utils.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/entities/schedule_entities.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/services/conflict_detector.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/services/coverage_calculator.dart';
import 'package:reception_workforce_scheduler/features/employees/domain/entities/employee.dart';
import 'package:reception_workforce_scheduler/features/areas/domain/entities/reception_area.dart';
import 'package:reception_workforce_scheduler/features/shifts/domain/entities/shift_template.dart';
import 'package:reception_workforce_scheduler/features/shifts/domain/work_periods.dart';
import 'package:reception_workforce_scheduler/features/availability/domain/entities/availability_block.dart';
import 'package:reception_workforce_scheduler/features/leaves/domain/entities/leave_request.dart';
import 'package:reception_workforce_scheduler/features/staffing/domain/entities/staffing_requirement.dart';
import 'package:reception_workforce_scheduler/features/settings/domain/entities/system_settings.dart';

/// Smart schedule generator. Produces a DRAFT schedule only - it never
/// publishes. Validation results included in [GenerationResult] come from the
/// ConflictDetector/CoverageCalculator engines, so validity claims are always
/// engine-confirmed.
///
/// Hard constraints (an ineligible employee is never assigned):
/// - no overlapping assignment
/// - per-employee maximum weekly hours
/// - maximum consecutive working days
/// - availability blocks and approved leaves
/// - area qualification (employee.allowedAreaIds, empty = unrestricted)
/// - only people with autoSchedule (the manager is placed by hand)
/// - only the shifts a person normally works (usualShiftIds), when set
///
/// A person's usual shift may be long (8-10, 8pm-10am): it fills every part
/// of the day it covers more than half of. When they have a different fixed
/// place for another part of the day, the shift is split at that boundary.
///
/// Soft objectives (greedy scoring):
/// - fair distribution of total hours (highest weight)
/// - fair distribution of night shifts
/// - fair distribution of weekend shifts
/// - slight preference for shorter shifts over long ones
/// - preferred area priority (lower index = higher priority)
/// Why an employee cannot take a shift. Null from the blocker check means the
/// employee satisfies every hard rule.
enum AssignBlocker {
  inactive,
  area,
  overlap,
  weeklyHours,
  availability,
  leave,
  consecutiveDays,

  /// Back-to-back shifts would make one stretch longer than the daily limit.
  dailyHours,

  /// Too little rest since (or before) another shift.
  rest,
}

class ScheduleGenerator {
  final SystemSettings settings;
  final List<Employee> employees;
  final List<ReceptionArea> areas;
  final List<StaffingRequirementEntity> requirements;
  final List<ShiftTemplateEntity> shiftTemplates;
  final List<AvailabilityBlock> availabilities;
  final List<LeaveRequest> leaves;
  final List<ScheduleAssignment> fixedAssignments;
  final DateTime weekStart;
  final String createdBy;

  ScheduleGenerator({
    required this.settings,
    required this.employees,
    required this.areas,
    required this.requirements,
    this.shiftTemplates = const [],
    this.availabilities = const [],
    this.leaves = const [],
    this.fixedAssignments = const [],
    required this.weekStart,
    required this.createdBy,
  });

  GenerationResult generate() {
    final start = DateTimeUtils.getStartOfWeek(weekStart);
    final working = [...fixedAssignments];
    final unfilled = <UnfilledSlot>[];
    final warnings = <String>[];
    final resolved = resolveRequirements(requirements, shiftTemplates);

    for (var d = 0; d < 7; d++) {
      final day = start.add(Duration(days: d));
      final openings = <_Opening>[];
      for (final req in resolved) {
        if (req.dayOfWeek != 0 && req.dayOfWeek != day.weekday) continue;
        final need = req.requiredCount - _coveredCount(req, day, working);
        if (need > 0) {
          openings.add(_Opening(req: req, remaining: need));
        }
      }

      // Scarcest remaining opening first so a preferred area never steals
      // the only person who can cover another required slot.
      while (openings.any((o) => o.remaining > 0)) {
        openings.sort((a, b) {
          if (a.remaining <= 0 && b.remaining <= 0) return 0;
          if (a.remaining <= 0) return 1;
          if (b.remaining <= 0) return -1;
          final aSlot = _slotFor(a.req, day);
          final bSlot = _slotFor(b.req, day);
          final aElig = _eligibleCount(a.req.areaId, aSlot, working);
          final bElig = _eligibleCount(b.req.areaId, bSlot, working);
          if (aElig != bElig) return aElig.compareTo(bElig);
          final aOver = a.req.isOvernightWindow ? 0 : 1;
          final bOver = b.req.isOvernightWindow ? 0 : 1;
          if (aOver != bOver) return aOver - bOver;
          return a.req.areaId.compareTo(b.req.areaId);
        });
        final opening = openings.first;
        final req = opening.req;
        final slot = _slotFor(req, day);
        final pick = _pickBestEmployee(req.areaId, slot, working, req: req);
        if (pick == null) {
          unfilled.add(UnfilledSlot(
            date: day,
            areaId: req.areaId,
            startMinute: req.startMinute,
            endMinute: req.endMinute,
            missing: openings.first.remaining,
          ));
          openings.first.remaining = 0;
          continue;
        }
        final created = _shiftsFor(pick, req, day, working, openings);
        working.addAll(created);
        var filledCurrent = false;
        for (final o in openings) {
          if (o.remaining <= 0) continue;
          if (_fills(created, o.req, day)) {
            o.remaining--;
            if (identical(o, opening)) filledCurrent = true;
          }
        }
        // Never loop forever on an opening the new shift did not count for.
        if (!filledCurrent && opening.remaining > 0) opening.remaining--;
      }
    }

    // Warnings about employees who hit their hour cap.
    for (final e in employees) {
      final limit =
          e.maxWeeklyHours > 0 ? e.maxWeeklyHours : settings.maxWeeklyHours;
      final hours = _hoursInWeek(e.id, working, start);
      if (hours >= limit - 0.01 && hours > 0) {
        warnings.add(
            '${e.fullName} reached their maximum weekly hours (${_fmt(hours)}h)');
      }
    }

    // ---- Engine-confirmed validation (never trust the generator itself) ----
    final detector = ConflictDetector(
      settings: settings,
      areas: areas,
      employees: employees,
      availabilities: availabilities,
      leaves: leaves,
      staffingRequirements: requirements,
      shiftTemplates: shiftTemplates,
    );
    final conflictsMap = detector.validateSchedule(working);
    final conflicts = <ScheduleConflict>[];
    for (final c in conflictsMap.values) {
      conflicts.addAll(c);
    }
    final staffingConflicts = detector.detectStaffingGaps(working);

    final coverageReport = const CoverageCalculator().calculateForWeek(
      weekStart: start,
      assignments: working,
      requirements: resolved,
    );

    final hasErrors =
        conflicts.any((c) => c.severity == ConflictSeverity.error);
    final isValid = !hasErrors &&
        staffingConflicts.isEmpty &&
        unfilled.isEmpty &&
        coverageReport.totalMissing == 0;

    if (!isValid) {
      warnings.add(_explain(
          isValid, hasErrors, staffingConflicts, unfilled, coverageReport));
    }

    final draft = WeeklySchedule(
      id: '${start.year}-${start.month}-${start.day}',
      weekStartDate: start,
      weekEndDate: start.add(const Duration(days: 6, hours: 23, minutes: 59)),
      version: 1,
      status: ScheduleStatus.draft, // NEVER published automatically.
      createdBy: createdBy,
      assignments: List.unmodifiable(working),
    );

    return GenerationResult(
      draft: draft,
      coverageReport: coverageReport,
      conflicts: conflicts,
      staffingConflicts: staffingConflicts,
      warnings: warnings,
      unfilled: unfilled,
      employeeStats: _buildStats(working, start),
      isFullyValid: isValid,
    );
  }

  // ---------------------------------------------------------------- helpers

  _TimeWindow _slotFor(ResolvedRequirement req, DateTime day) {
    // The requirement's window comes from its shift template (already
    // resolved); overnight windows end on the next day.
    final start = day.add(Duration(minutes: req.startMinute));
    final end = req.isOvernightWindow
        ? day.add(Duration(days: 1, minutes: req.endMinute))
        : day.add(Duration(minutes: req.endMinute));
    return _TimeWindow(start, end);
  }

  /// How many employees already cover the requirement window based on fixed
  /// assignments, measured by the coverage engine's guaranteed concurrency.
  int _coveredCount(ResolvedRequirement req, DateTime day,
      List<ScheduleAssignment> assignments) {
    final dayResult = const CoverageCalculator().calculateForDay(
      day: day,
      assignments: assignments,
      requirements: [req],
    );
    if (dayResult.intervals.isEmpty) return 0;
    return dayResult.intervals.first.scheduledCount;
  }

  /// People the generator may place: active, not left out (the manager),
  /// and normally working a shift that fills this window.
  Iterable<Employee> _pool(ResolvedRequirement? req) => employees.where((e) =>
      e.isActive && e.autoSchedule && (req == null || _worksWindow(e, req)));

  int _eligibleCount(
      String areaId, _TimeWindow slot, List<ScheduleAssignment> working) {
    var n = 0;
    for (final e in _pool(null)) {
      if (_scoreCandidate(e, slot, areaId, working) != null) n++;
    }
    return n;
  }

  /// Picks the eligible employee with the best (lowest) score, or null when
  /// nobody satisfies all hard constraints.
  Employee? _pickBestEmployee(
      String areaId, _TimeWindow slot, List<ScheduleAssignment> working,
      {ResolvedRequirement? req}) {
    Employee? best;
    var bestScore = double.infinity;

    final sortedEmployees = [..._pool(req)]
      ..sort((a, b) => a.id.compareTo(b.id));
    for (final e in sortedEmployees) {
      final score = _scoreCandidate(e, slot, areaId, working);
      if (score != null && score < bestScore) {
        bestScore = score;
        best = e;
      }
    }
    return best;
  }

  /// Public scoring entry point for external tools (e.g. the AI assistant):
  /// returns null when the employee violates any hard constraint for the
  /// given concrete time window, otherwise the fairness score (lower=better).
  double? scoreCandidateForWindow(
    Employee e,
    DateTime windowStart,
    DateTime windowEnd,
    String areaId,
    List<ScheduleAssignment> working,
  ) {
    return _scoreCandidate(
        e, _TimeWindow(windowStart, windowEnd), areaId, working);
  }

  /// Ranks every eligible employee for one concrete window (best first).
  /// Used by the gap fixer: it never returns someone who breaks a hard rule.
  List<GapCandidate> rankCandidates(
    String areaId,
    DateTime windowStart,
    DateTime windowEnd,
    List<ScheduleAssignment> working, {
    int limit = 5,
  }) {
    final slot = _TimeWindow(windowStart, windowEnd);
    final ranked = <GapCandidate>[];
    for (final e in employees) {
      var score = _scoreCandidate(e, slot, areaId, working);
      if (score == null) continue;
      // The manager and people outside their usual shifts come last.
      if (!e.autoSchedule) score += 1000;
      final cap =
          e.maxWeeklyHours > 0 ? e.maxWeeklyHours : settings.maxWeeklyHours;
      ranked.add(GapCandidate(
        employee: e,
        score: score,
        weekHoursAfter: _hoursInWeek(e.id, working, weekStart) + slot.hours,
        weeklyLimit: cap,
        isPreferredArea: e.preferenceRank(areaId) == 0,
      ));
    }
    ranked.sort((a, b) {
      final c = a.score.compareTo(b.score);
      return c != 0 ? c : a.employee.id.compareTo(b.employee.id);
    });
    return ranked.take(limit).toList();
  }

  /// Public hard-rule check for one concrete window: why [e] cannot take it,
  /// or null when every rule is satisfied. Used for drag-and-drop feedback.
  AssignBlocker? blockerForWindow(
    Employee e,
    DateTime windowStart,
    DateTime windowEnd,
    String areaId,
    List<ScheduleAssignment> working,
  ) {
    return _hardBlocker(
        e, _TimeWindow(windowStart, windowEnd), areaId, working);
  }

  AssignBlocker? _hardBlocker(Employee e, _TimeWindow slot, String areaId,
      List<ScheduleAssignment> working) {
    if (!e.isActive) return AssignBlocker.inactive;
    if (!e.isAllowedInArea(areaId)) return AssignBlocker.area;

    final slotHours = slot.hours;
    final limit =
        e.maxWeeklyHours > 0 ? e.maxWeeklyHours : settings.maxWeeklyHours;
    final currentHours = _hoursInWeek(e.id, working, weekStart);
    if (currentHours + slotHours > limit + 0.01) {
      return AssignBlocker.weeklyHours;
    }

    final mine = working.where((a) => a.employeeId == e.id).toList();
    for (final a in mine) {
      if (slot.start.isBefore(a.endDateTime) &&
          a.startDateTime.isBefore(slot.end)) {
        return AssignBlocker.overlap;
      }
    }

    final rule = checkWorkRules(
        start: slot.start, end: slot.end, others: mine, settings: settings);
    if (rule != null) {
      return rule.kind == WorkRuleKind.tooLong
          ? AssignBlocker.dailyHours
          : AssignBlocker.rest;
    }

    for (final block in availabilities) {
      if (block.employeeId != e.id || block.isAvailable) continue;
      if (_overlapsBlock(slot, block)) return AssignBlocker.availability;
    }

    for (final leave in leaves) {
      if (leave.employeeId != e.id || leave.status != LeaveStatus.approved) {
        continue;
      }
      if (slot.start.isBefore(leave.endDateTime) &&
          leave.startDateTime.isBefore(slot.end)) {
        return AssignBlocker.leave;
      }
    }

    final slotDay = DateTime(slot.start.year, slot.start.month, slot.start.day);
    final dates = <DateTime>{
      ...mine.map((a) => DateTime(
          a.startDateTime.year, a.startDateTime.month, a.startDateTime.day)),
      slotDay,
    };
    var streak = 1;
    var cursor = slotDay;
    while (dates.contains(cursor.subtract(const Duration(days: 1)))) {
      cursor = cursor.subtract(const Duration(days: 1));
      streak++;
    }
    final limitDays = settings.maxConsecutiveWorkingDays <= 0
        ? 7
        : settings.maxConsecutiveWorkingDays;
    if (streak > limitDays) return AssignBlocker.consecutiveDays;
    return null;
  }

  /// Full eligibility check + soft scoring in one pass. Returns null when the
  /// employee violates any hard constraint.
  /// Hard constraints first (null = ineligible). Soft score is
  /// `preferenceRank` (dominates) then fairness of hours/nights/weekends.
  double? _scoreCandidate(Employee e, _TimeWindow slot, String areaId,
      List<ScheduleAssignment> working) {
    if (_hardBlocker(e, slot, areaId, working) != null) return null;
    // Weekly days off: the generator leaves them free (a person can still be
    // placed there by hand; the week report then lists it).
    if (e.isDayOff(slot.start)) return null;

    final slotHours = slot.hours;
    final limit =
        e.maxWeeklyHours > 0 ? e.maxWeeklyHours : settings.maxWeeklyHours;
    final currentHours = _hoursInWeek(e.id, working, weekStart);
    final mine = working.where((a) => a.employeeId == e.id).toList();

    // ---------------- soft scoring (lower is better) ----------------
    final nights = mine.where((a) => _isNight(a)).length;
    final weekendShifts =
        mine.where((a) => a.startDateTime.weekday >= 6).length;
    final isNightSlot = _isNightWindow(slot);
    final isWeekendSlot = slot.start.weekday >= 6;

    // Preference rank (0 = highest) outweighs fairness so an eligible
    // employee is steered to their top area when several are open. Fairness
    // still breaks ties among the same rank.
    const preferenceWeight = 10.0;
    var score = preferenceWeight * e.preferenceRank(areaId);
    // A fixed place beats everything else: its owner goes there first and
    // is only borrowed elsewhere when nobody else can go.
    final home = e.homeAreaFor(_periodOfWindow(slot));
    if (home != null) score += home == areaId ? -100.0 : 50.0;
    score += 3.0 * ((currentHours + slotHours) / limit);
    score += 1.0 * (nights + (isNightSlot ? 1 : 0));
    score += 0.5 * (weekendShifts + (isWeekendSlot ? 1 : 0));
    score += 0.01 * slotHours;
    return score;
  }

  // ------------------------------------------------- usual & split shifts

  int _minuteOfDay(DateTime t, DateTime day) =>
      t.difference(DateTime(day.year, day.month, day.day)).inMinutes;

  WorkPeriod _periodOfWindow(_TimeWindow w) {
    final day = DateTime(w.start.year, w.start.month, w.start.day);
    return mainPeriodOf(
        _minuteOfDay(w.start, day), w.end.difference(w.start).inMinutes);
  }

  int _reqLength(ResolvedRequirement r) =>
      (r.isOvernightWindow ? r.endMinute + 1440 : r.endMinute) - r.startMinute;

  int _overlapMinutes(int s1, int e1, int s2, int e2) {
    final s = s1 > s2 ? s1 : s2;
    final e = e1 < e2 ? e1 : e2;
    return e > s ? e - s : 0;
  }

  /// Whether a stretch [startMinute, endMinute) on the requirement's day
  /// counts for its window.
  bool _countsFor(int startMinute, int endMinute, ResolvedRequirement r) {
    final len = _reqLength(r);
    return countsForWindow(
        _overlapMinutes(
            startMinute, endMinute, r.startMinute, r.startMinute + len),
        len);
  }

  List<ShiftTemplateEntity> _usualTemplates(Employee e) {
    final byId = {for (final t in shiftTemplates) t.templateId: t};
    return [
      for (final id in e.usualShiftIds)
        if (byId[id] != null && byId[id]!.isActive) byId[id]!,
    ];
  }

  /// True when [e] has no usual shifts, or one of them fills [req].
  bool _worksWindow(Employee e, ResolvedRequirement req) {
    final usual = _usualTemplates(e);
    if (usual.isEmpty) return true;
    return usual.any((t) {
      final s = t.startMinute % 1440;
      return _countsFor(s, s + t.durationMinutes, req);
    });
  }

  /// Whether any of [shifts] (placed on [day]) counts for [req].
  bool _fills(
      List<ScheduleAssignment> shifts, ResolvedRequirement req, DateTime day) {
    final d = DateTime(day.year, day.month, day.day);
    if (req.dayOfWeek != 0 && req.dayOfWeek != d.weekday) return false;
    return shifts.any((a) =>
        a.areaId == req.areaId &&
        _countsFor(_minuteOfDay(a.startDateTime, d),
            _minuteOfDay(a.endDateTime, d), req));
  }

  /// The shift(s) to create when [e] takes [req] on [day]: their best usual
  /// shift (the one filling the most open needs, then the shortest), split
  /// where their fixed place changes; or the plain window when they have no
  /// usual shift that fits.
  List<ScheduleAssignment> _shiftsFor(
    Employee e,
    ResolvedRequirement req,
    DateTime day,
    List<ScheduleAssignment> working,
    List<_Opening> openings,
  ) {
    final d = DateTime(day.year, day.month, day.day);
    final reqPeriod = mainPeriodOf(req.startMinute, _reqLength(req));
    List<ScheduleAssignment>? best;
    var bestValue = -1;
    var bestMinutes = 1 << 30;
    for (final t in _usualTemplates(e)) {
      final start = t.startMinute % 1440;
      if (!_countsFor(start, start + t.durationMinutes, req)) continue;
      final shifts = _piecesFor(e, req, reqPeriod, d, start, t, working);
      if (shifts == null) continue;
      var value = 0;
      for (final o in openings) {
        if (o.remaining > 0 && _fills(shifts, o.req, d)) value++;
      }
      if (value > bestValue ||
          (value == bestValue && t.durationMinutes < bestMinutes)) {
        best = shifts;
        bestValue = value;
        bestMinutes = t.durationMinutes;
      }
    }
    if (best != null) return best;
    final slot = _slotFor(req, d);
    return [_make(e, req.areaId, d, slot.start, slot.end, req.shiftTemplateId)];
  }

  /// [t] placed on [day] for [e], cut into one shift per place. The part of
  /// the day being filled always goes to [req]'s area; other parts go to the
  /// person's fixed place there, if any. Null when a piece breaks a rule.
  List<ScheduleAssignment>? _piecesFor(
    Employee e,
    ResolvedRequirement req,
    WorkPeriod reqPeriod,
    DateTime day,
    int start,
    ShiftTemplateEntity t,
    List<ScheduleAssignment> working,
  ) {
    final merged = <List<Object>>[]; // [startMinute, endMinute, areaId]
    for (final p in splitByPeriod(start, t.durationMinutes)) {
      final area = p.period == reqPeriod
          ? req.areaId
          : (e.homeAreaFor(p.period) ?? req.areaId);
      if (merged.isNotEmpty && merged.last[2] == area) {
        merged.last[1] = p.endMinute;
      } else {
        merged.add([p.startMinute, p.endMinute, area]);
      }
    }
    final whole = merged.length == 1;
    final out = <ScheduleAssignment>[];
    for (final m in merged) {
      final s = day.add(Duration(minutes: m[0] as int));
      final en = day.add(Duration(minutes: m[1] as int));
      final area = m[2] as String;
      if (e.isDayOff(s) ||
          _hardBlocker(e, _TimeWindow(s, en), area, [...working, ...out]) !=
              null) {
        return null;
      }
      out.add(_make(e, area, day, s, en, whole ? t.templateId : null));
    }
    return out;
  }

  ScheduleAssignment _make(Employee e, String areaId, DateTime day,
          DateTime start, DateTime end, String? templateId) =>
      ScheduleAssignment(
        id: const Uuid().v4(),
        employeeId: e.id,
        areaId: areaId,
        scheduledDate: DateTime(day.year, day.month, day.day),
        startDateTime: start,
        endDateTime: end,
        shiftTemplateId: templateId,
        status: AssignmentStatus.draft,
        createdBy: createdBy,
        updatedBy: createdBy,
      );

  bool _overlapsBlock(_TimeWindow slot, AvailabilityBlock block) =>
      block.overlaps(slot.start, slot.end);

  bool _isNight(ScheduleAssignment a) =>
      a.isOvernight || a.startDateTime.hour >= 21;

  bool _isNightWindow(_TimeWindow w) =>
      w.end.isBefore(w.start) ||
      w.start
              .difference(DateTime(w.start.year, w.start.month, w.start.day))
              .inMinutes >=
          1260;

  double _hoursInWeek(String employeeId, List<ScheduleAssignment> list,
      DateTime weekStartDate) {
    final s = DateTimeUtils.getStartOfWeek(weekStartDate);
    final e2 = s.add(const Duration(days: 7));
    return list
        .where((a) =>
            a.employeeId == employeeId &&
            !a.startDateTime.isBefore(s) &&
            a.startDateTime.isBefore(e2))
        .fold(0.0, (sum, a) => sum + a.duration.inMinutes / 60.0);
  }

  List<EmployeeGenerationStats> _buildStats(
      List<ScheduleAssignment> working, DateTime weekStartDate) {
    final stats = <EmployeeGenerationStats>[];
    final ids = working.map((a) => a.employeeId).toSet();
    for (final id in ids) {
      final mine = working.where((a) => a.employeeId == id).toList();
      stats.add(EmployeeGenerationStats(
        employeeId: id,
        totalHours: mine.fold(0.0, (s, a) => s + a.duration.inMinutes / 60.0),
        shiftCount: mine.length,
        nightShifts: mine.where(_isNight).length,
        weekendShifts: mine.where((a) => a.startDateTime.weekday >= 6).length,
      ));
    }
    stats.sort((a, b) => a.employeeId.compareTo(b.employeeId));
    return stats;
  }

  String _explain(
      bool valid,
      bool hasErrors,
      List<ScheduleConflict> staffingConflicts,
      List<UnfilledSlot> unfilled,
      WeekCoverageResult coverage) {
    final parts = <String>[];
    parts.add('Coverage ${coverage.coveragePercentage.toStringAsFixed(1)}% '
        '(${coverage.totalScheduled}/${coverage.totalRequired})');
    if (unfilled.isNotEmpty) {
      final totalMissing = unfilled.fold(0, (s, u) => s + u.missing);
      parts.add('$totalMissing required slot(s) could not be filled:');
      for (final u in unfilled.take(10)) {
        parts.add(
            '  • ${u.areaId} ${u.windowLabel} on ${u.dateLabel}: missing ${u.missing}');
      }
    }
    if (hasErrors) {
      parts.add('Validation reported blocking conflicts that need review.');
    }
    if (staffingConflicts.isNotEmpty && unfilled.isEmpty) {
      parts.add(
          '${staffingConflicts.length} staffing gap(s) remain despite full assignment attempts.');
    }
    return parts.join('\n');
  }

  String _fmt(double v) => v.toStringAsFixed(1);
}

class _Opening {
  final ResolvedRequirement req;
  int remaining;
  _Opening({required this.req, required this.remaining});
}

class _TimeWindow {
  final DateTime start;
  final DateTime end;
  const _TimeWindow(this.start, this.end);

  double get hours => end.difference(start).inMinutes / 60.0;
}

/// One ranked suggestion for filling a staffing gap.
class GapCandidate {
  final Employee employee;
  final double score;
  final double weekHoursAfter;
  final double weeklyLimit;
  final bool isPreferredArea;

  const GapCandidate({
    required this.employee,
    required this.score,
    required this.weekHoursAfter,
    required this.weeklyLimit,
    required this.isPreferredArea,
  });
}

class UnfilledSlot {
  final DateTime date;
  final String areaId;
  final int startMinute;
  final int endMinute;
  final int missing;

  const UnfilledSlot({
    required this.date,
    required this.areaId,
    required this.startMinute,
    required this.endMinute,
    required this.missing,
  });

  String get windowLabel {
    String f(int m) =>
        '${((m % 1440) ~/ 60).toString().padLeft(2, '0')}:${((m % 1440) % 60).toString().padLeft(2, '0')}';
    return '${f(startMinute)}→${f(endMinute)}';
  }

  String get dateLabel =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}

class EmployeeGenerationStats {
  final String employeeId;
  final double totalHours;
  final int shiftCount;
  final int nightShifts;
  final int weekendShifts;

  const EmployeeGenerationStats({
    required this.employeeId,
    required this.totalHours,
    required this.shiftCount,
    required this.nightShifts,
    required this.weekendShifts,
  });
}

class GenerationResult {
  final WeeklySchedule draft;
  final WeekCoverageResult coverageReport;
  final List<ScheduleConflict> conflicts;

  /// Staffing gaps reported by the validation engine.
  final List<ScheduleConflict> staffingConflicts;
  final List<String> warnings;
  final List<UnfilledSlot> unfilled;
  final List<EmployeeGenerationStats> employeeStats;

  /// True only when the validation engines confirm zero errors, zero staffing
  /// gaps and zero missing coverage. The generator never self-certifies.
  final bool isFullyValid;

  const GenerationResult({
    required this.draft,
    required this.coverageReport,
    required this.conflicts,
    required this.staffingConflicts,
    required this.warnings,
    required this.unfilled,
    required this.employeeStats,
    required this.isFullyValid,
  });

  bool get hasErrors =>
      conflicts.any((c) => c.severity == ConflictSeverity.error);
}
