import 'package:reception_workforce_scheduler/core/live_reads.dart';
import 'package:reception_workforce_scheduler/features/audit/data/audit_log.dart';
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:reception_workforce_scheduler/features/notifications/data/notify.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reception_workforce_scheduler/core/constants/enums.dart';
import 'package:reception_workforce_scheduler/core/utils/date_time_utils.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/entities/schedule_entities.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/services/conflict_detector.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/services/coverage_calculator.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/repositories/schedule_repository.dart';
import 'package:reception_workforce_scheduler/features/employees/domain/entities/employee.dart';
import 'package:reception_workforce_scheduler/features/areas/domain/entities/reception_area.dart';
import 'package:reception_workforce_scheduler/features/availability/domain/entities/availability_block.dart';
import 'package:reception_workforce_scheduler/features/leaves/domain/entities/leave_request.dart';
import 'package:reception_workforce_scheduler/features/staffing/domain/entities/staffing_requirement.dart';
import 'package:reception_workforce_scheduler/features/settings/domain/entities/system_settings.dart';
import 'package:reception_workforce_scheduler/features/shifts/domain/entities/shift_template.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/services/schedule_generator.dart';
import 'package:uuid/uuid.dart';
import 'package:reception_workforce_scheduler/features/attendance/data/attendance_repository.dart';
import 'package:reception_workforce_scheduler/features/attendance/domain/entities/attendance_record.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/services/gap_finder.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/services/schedule_merge.dart';

class SchedulerState {
  final bool isLoading;

  /// Why the week could not be loaded (shown as a friendly message).
  final Object? error;
  final DateTime weekStart;
  final WeeklySchedule? schedule;
  final List<Employee> employees;
  final List<ReceptionArea> areas;
  final SystemSettings? settings;
  final List<StaffingRequirementEntity> staffingRequirements;
  final List<ShiftTemplateEntity> shiftTemplates;
  final List<AvailabilityBlock> availabilities;
  final List<LeaveRequest> leaves;
  final Map<String, List<ScheduleConflict>> conflictsByAssignment;
  final List<ScheduleConflict> staffingConflicts;
  final WeekCoverageResult? weekCoverage;
  final Set<String> overriddenAssignmentIds;
  final bool hasUnsavedChanges;
  final ScheduleAssignment? selectedAssignment;

  /// The week is published and the admin saved edits that employees do not
  /// see yet (they wait for "publish changes").
  final bool pendingEdits;

  bool get isPublished => schedule?.status == ScheduleStatus.published;

  /// Problems that must be fixed before publishing: errors on shifts the
  /// manager has not explicitly kept, plus staffing errors. Each once.
  List<ScheduleConflict> get mustFix {
    final seen = <String>{};
    final out = <ScheduleConflict>[];
    void add(ScheduleConflict c) {
      if (c.severity == ConflictSeverity.error && seen.add(c.id)) out.add(c);
    }

    conflictsByAssignment.forEach((id, list) {
      if (overriddenAssignmentIds.contains(id)) return;
      list.forEach(add);
    });
    staffingConflicts.forEach(add);
    return out;
  }

  /// Published, with saved or unsaved edits employees have not received.
  bool get hasUnpublishedEdits =>
      isPublished && (pendingEdits || hasUnsavedChanges);

  const SchedulerState({
    this.isLoading = false,
    this.error,
    required this.weekStart,
    this.schedule,
    this.employees = const [],
    this.areas = const [],
    this.settings,
    this.staffingRequirements = const [],
    this.shiftTemplates = const [],
    this.availabilities = const [],
    this.leaves = const [],
    this.conflictsByAssignment = const {},
    this.staffingConflicts = const [],
    this.weekCoverage,
    this.overriddenAssignmentIds = const {},
    this.hasUnsavedChanges = false,
    this.selectedAssignment,
    this.pendingEdits = false,
  });

  SchedulerState copyWith({
    bool? isLoading,
    Object? error,
    DateTime? weekStart,
    WeeklySchedule? schedule,
    List<Employee>? employees,
    List<ReceptionArea>? areas,
    SystemSettings? settings,
    List<StaffingRequirementEntity>? staffingRequirements,
    List<ShiftTemplateEntity>? shiftTemplates,
    List<AvailabilityBlock>? availabilities,
    List<LeaveRequest>? leaves,
    Map<String, List<ScheduleConflict>>? conflictsByAssignment,
    List<ScheduleConflict>? staffingConflicts,
    WeekCoverageResult? weekCoverage,
    Set<String>? overriddenAssignmentIds,
    bool? hasUnsavedChanges,
    ScheduleAssignment? selectedAssignment,
    bool? pendingEdits,
    bool clearError = false,
    bool clearSelectedAssignment = false,
  }) {
    return SchedulerState(
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      weekStart: weekStart ?? this.weekStart,
      schedule: schedule ?? this.schedule,
      employees: employees ?? this.employees,
      areas: areas ?? this.areas,
      settings: settings ?? this.settings,
      staffingRequirements: staffingRequirements ?? this.staffingRequirements,
      shiftTemplates: shiftTemplates ?? this.shiftTemplates,
      availabilities: availabilities ?? this.availabilities,
      leaves: leaves ?? this.leaves,
      conflictsByAssignment:
          conflictsByAssignment ?? this.conflictsByAssignment,
      staffingConflicts: staffingConflicts ?? this.staffingConflicts,
      weekCoverage: weekCoverage ?? this.weekCoverage,
      overriddenAssignmentIds:
          overriddenAssignmentIds ?? this.overriddenAssignmentIds,
      hasUnsavedChanges: hasUnsavedChanges ?? this.hasUnsavedChanges,
      pendingEdits: pendingEdits ?? this.pendingEdits,
      selectedAssignment: clearSelectedAssignment
          ? null
          : (selectedAssignment ?? this.selectedAssignment),
    );
  }
}

class SchedulerViewModel extends StateNotifier<SchedulerState> {
  final ScheduleRepository repository;
  final FirebaseFirestore firestore;
  final String currentUserId;
  int _loadToken = 0;

  /// Bumped by every save of the week. A load that started before a save
  /// must not put back the older copy (its stale `updatedAt` would make the
  /// next save look like someone else's edit).
  int _saves = 0;

  /// The assignments as last loaded from / saved to the server. A save
  /// conflict re-applies this editor's changes relative to this baseline.
  List<ScheduleAssignment> _base = const [];

  SchedulerViewModel({
    required this.repository,
    required this.firestore,
    required this.currentUserId,
  }) : super(SchedulerState(
            weekStart: DateTimeUtils.getStartOfWeek(DateTime.now())));

  Future<void> loadWeek(DateTime weekStart) async {
    final token = ++_loadToken;
    final saves = _saves;
    state =
        state.copyWith(isLoading: true, clearError: true, weekStart: weekStart);
    try {
      final fetchedWeekStart = DateTimeUtils.getStartOfWeek(weekStart);
      final results = await Future.wait([
        repository.getScheduleByWeek(fetchedWeekStart),
        _fetchEmployees(),
        _fetchAreas(),
        _fetchSettings(),
        _fetchStaffingRequirements(),
        _fetchAvailabilities(fetchedWeekStart),
        _fetchLeaves(fetchedWeekStart),
        _fetchShiftTemplates(),
      ]);

      // A newer loadWeek call superseded this one - discard the stale data.
      if (!mounted || token != _loadToken) return;

      var schedule = results[0] as WeeklySchedule?;
      final savedMeanwhile = _saves != saves &&
          state.schedule != null &&
          sameWeek(state.schedule!.weekStartDate, fetchedWeekStart);
      final employees = results[1] as List<Employee>;
      final areas = results[2] as List<ReceptionArea>;
      final settings = results[3] as SystemSettings?;
      final staffing = results[4] as List<StaffingRequirementEntity>;
      final availabilities = results[5] as List<AvailabilityBlock>;
      final leaves = results[6] as List<LeaveRequest>;
      final templates = results[7] as List<ShiftTemplateEntity>;

      // A published week may have saved edits waiting to be published:
      // the editor continues from those, employees still see the live week.
      var pending = false;
      if (schedule != null && schedule.status == ScheduleStatus.published) {
        WeeklySchedule? edits;
        try {
          edits = await repository.getPendingEdits(fetchedWeekStart);
        } catch (_) {
          edits = null;
        }
        if (!mounted || token != _loadToken) return;
        if (edits != null) {
          schedule = edits.copyWith(
            status: ScheduleStatus.published,
            publishedAt: schedule.publishedAt,
            updatedAt: schedule.updatedAt,
          );
          pending = true;
        }
      }

      final newSchedule = savedMeanwhile
          ? state.schedule!
          : schedule ??
              WeeklySchedule(
                id: '${fetchedWeekStart.year}-${fetchedWeekStart.month}-${fetchedWeekStart.day}',
                weekStartDate: fetchedWeekStart,
                weekEndDate: fetchedWeekStart
                    .add(const Duration(days: 6, hours: 23, minutes: 59)),
                version: 1,
                status: ScheduleStatus.draft,
                createdBy: currentUserId,
                assignments: [],
              );

      if (!savedMeanwhile) _base = newSchedule.assignments;
      state = state.copyWith(
        isLoading: false,
        schedule: newSchedule,
        employees: employees,
        areas: areas,
        settings: settings,
        staffingRequirements: staffing,
        availabilities: availabilities,
        leaves: leaves,
        shiftTemplates: templates,
        hasUnsavedChanges: savedMeanwhile ? state.hasUnsavedChanges : false,
        pendingEdits: savedMeanwhile ? state.pendingEdits : pending,
      );
      _recomputeConflicts();
    } catch (e) {
      if (!mounted || token != _loadToken) return;
      state = state.copyWith(isLoading: false, error: e);
    }
  }

  /// Loads the latest saved version of the week and applies this editor's
  /// unsaved changes on top of it (merged on the assignment id). Used after a
  /// save conflict: nothing is lost and the next save is accepted. Returns how
  /// many of this editor's changes were re-applied.
  Future<int> reloadAndReapply() async {
    final local = state.schedule;
    if (local == null) return 0;
    final weekStart = DateTimeUtils.getStartOfWeek(local.weekStartDate);
    final latest = await repository.getLatest(weekStart);
    final remote = latest.week;
    var remoteAssignments = remote?.assignments ?? const <ScheduleAssignment>[];
    var pending = false;
    final edits = latest.pending;
    if (remote != null &&
        remote.status == ScheduleStatus.published &&
        edits != null) {
      remoteAssignments = edits.assignments;
      pending = true;
    }
    final merged = mergeScheduleEdits(
      base: _base,
      local: local.assignments,
      remote: remoteAssignments,
    );
    _base = remoteAssignments;
    final next = (remote ?? local).copyWith(
      assignments: merged.assignments,
      updatedAt: remote?.updatedAt,
    );
    state = state.copyWith(
      schedule: next,
      hasUnsavedChanges: merged.applied > 0,
      pendingEdits: pending,
      clearSelectedAssignment: true,
      clearError: true,
    );
    _recomputeConflicts();
    return merged.applied;
  }

  Future<List<Employee>> _fetchEmployees() async {
    final snapshot = await firestore.collection('employees').getLive();
    return snapshot.docs
        .map((doc) => _employeeFromDoc(doc.data()))
        .where((e) => e.isActive)
        .toList();
  }

  Employee _employeeFromDoc(Map<String, dynamic> data) {
    return Employee.fromMap(
      data['employeeId'] as String? ?? data['id'] as String? ?? '',
      data,
    );
  }

  Future<List<ReceptionArea>> _fetchAreas() async {
    final snapshot =
        await firestore.collection('areas').orderBy('orderIndex').getLive();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      return ReceptionArea(
        areaId: data['areaId'] as String? ?? doc.id,
        name: data['name'] as String? ?? '',
        description: data['description'] as String? ?? '',
        orderIndex: data['orderIndex'] as int? ?? 0,
        isActive: data['isActive'] as bool? ?? true,
      );
    }).toList();
  }

  Future<SystemSettings?> _fetchSettings() async {
    final doc =
        await firestore.collection('systemSettings').doc('default').getLive();
    if (!doc.exists) return null;
    return SystemSettings.fromMap(doc.id, doc.data()!);
  }

  Future<List<StaffingRequirementEntity>> _fetchStaffingRequirements() async {
    final snapshot =
        await firestore.collection('staffingRequirements').getLive();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      return StaffingRequirementEntity(
        requirementId: data['requirementId'] as String? ?? doc.id,
        areaId: data['areaId'] as String? ?? '',
        // 0 = applies to every day of the week.
        dayOfWeek: data['dayOfWeek'] as int? ?? 0,
        shiftTemplateId: data['shiftTemplateId'] as String? ?? '',
        requiredCount: data['requiredCount'] as int? ?? 1,
        minHoursPerWeek: data['minHoursPerWeek'] as int? ?? 0,
        createdAt: data['createdAt'] != null
            ? (data['createdAt'] as Timestamp).toDate()
            : DateTime.now(),
      );
    }).toList();
  }

  /// Loads every availability block that can affect the week: one-off blocks
  /// overlapping the window, plus all recurring blocks (they repeat weekly).
  Future<List<AvailabilityBlock>> _fetchAvailabilities(
      DateTime weekStart) async {
    final start = weekStart.subtract(const Duration(days: 1));
    final end = weekStart.add(const Duration(days: 8));
    final snapshot = await firestore.collection('availability').getLive();
    return snapshot.docs
        .map((doc) {
          final data = doc.data();
          return AvailabilityBlock(
            availabilityId: data['availabilityId'] as String? ?? doc.id,
            employeeId: data['employeeId'] as String? ?? '',
            startDateTime: (data['startDateTime'] as Timestamp).toDate(),
            endDateTime: (data['endDateTime'] as Timestamp).toDate(),
            isAvailable: data['isAvailable'] as bool? ?? true,
            isRecurring: data['isRecurring'] as bool? ?? false,
            recurrenceDays:
                (data['recurrenceDays'] as List?)?.cast<int>() ?? [],
            createdAt: data['createdAt'] != null
                ? (data['createdAt'] as Timestamp).toDate()
                : DateTime.now(),
          );
        })
        .where((b) =>
            b.isRecurring ||
            (b.startDateTime.isBefore(end) && b.endDateTime.isAfter(start)))
        .toList();
  }

  Future<List<LeaveRequest>> _fetchLeaves(DateTime weekStart) async {
    final start = weekStart.subtract(const Duration(days: 1));
    final end = weekStart.add(const Duration(days: 8));
    final snapshot = await firestore
        .collection('leaveRequests')
        .where('endDateTime', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .get();
    // Leaves starting after the window are irrelevant; ones that began earlier
    // but are still running are kept (they pass the endDateTime filter above).
    return snapshot.docs.where((doc) {
      final st = (doc.data()['startDateTime'] as Timestamp).toDate();
      return st.isBefore(end);
    }).map((doc) {
      final data = doc.data();
      return LeaveRequest(
        requestId: data['requestId'] as String? ?? doc.id,
        employeeId: data['employeeId'] as String? ?? '',
        type: LeaveType.values.firstWhere(
          (e) => e.name == (data['type'] as String? ?? 'other'),
          orElse: () => LeaveType.other,
        ),
        startDateTime: (data['startDateTime'] as Timestamp).toDate(),
        endDateTime: (data['endDateTime'] as Timestamp).toDate(),
        status: LeaveStatus.values.firstWhere(
          (e) => e.name == (data['status'] as String? ?? 'pending'),
          orElse: () => LeaveStatus.pending,
        ),
        notes: data['notes'] as String? ?? '',
        adminNotes: data['adminNotes'] as String? ?? '',
        createdAt: data['createdAt'] != null
            ? (data['createdAt'] as Timestamp).toDate()
            : DateTime.now(),
        approvedBy: data['approvedBy'] as String? ?? '',
        approvedAt: data['approvedAt'] != null
            ? (data['approvedAt'] as Timestamp).toDate()
            : DateTime.now(),
      );
    }).toList();
  }

  ConflictDetector _buildDetector() {
    return ConflictDetector(
      settings:
          state.settings ?? SystemSettings.defaults(updatedBy: currentUserId),
      areas: state.areas,
      employees: state.employees,
      availabilities: state.availabilities,
      leaves: state.leaves,
      staffingRequirements: state.staffingRequirements,
      shiftTemplates: state.shiftTemplates,
    );
  }

  void _recomputeConflicts() {
    if (state.schedule == null) return;
    final detector = _buildDetector();
    final conflicts = detector.validateSchedule(state.schedule!.assignments);
    final staffing = detector.detectStaffingGaps(state.schedule!.assignments);
    final coverage = const CoverageCalculator().calculateForWeek(
      weekStart: state.weekStart,
      assignments: state.schedule!.assignments,
      requirements:
          resolveRequirements(state.staffingRequirements, state.shiftTemplates),
    );
    state = state.copyWith(
      conflictsByAssignment: conflicts,
      staffingConflicts: staffing,
      weekCoverage: coverage,
    );
  }

  List<ScheduleConflict> getConflictsForAssignment(String assignmentId) {
    return state.conflictsByAssignment[assignmentId] ?? [];
  }

  bool hasBlockingConflicts(String assignmentId) {
    final conflicts = getConflictsForAssignment(assignmentId);
    return conflicts.any((c) =>
        c.severity == ConflictSeverity.error &&
        !state.overriddenAssignmentIds.contains(assignmentId));
  }

  // ---- Assignment mutations ----

  Future<void> _mutateAssignments(
      List<ScheduleAssignment> newAssignments, String? selectedId) async {
    if (state.schedule == null) return;
    final updated = state.schedule!.copyWith(assignments: newAssignments);
    state = state.copyWith(
      schedule: updated,
      hasUnsavedChanges: true,
      selectedAssignment: selectedId != null
          ? newAssignments.where((a) => a.id == selectedId).firstOrNull
          : state.selectedAssignment,
    );
    _recomputeConflicts();
  }

  ScheduleAssignment _newAssignment({
    required String employeeId,
    required String areaId,
    required DateTime date,
    required DateTime start,
    required DateTime end,
    String? shiftTemplateId,
    String? notes,
  }) {
    return ScheduleAssignment(
      id: const Uuid().v4(),
      employeeId: employeeId,
      areaId: areaId,
      scheduledDate: date,
      startDateTime: start,
      endDateTime: end,
      shiftTemplateId: shiftTemplateId,
      status: AssignmentStatus.draft,
      notes: notes,
      createdBy: currentUserId,
      updatedBy: currentUserId,
    );
  }

  Future<void> addAssignment({
    required String employeeId,
    required String areaId,
    required DateTime date,
    required TimeOfDay startTime,
    required TimeOfDay endTime,
    String? shiftTemplateId,
    String? notes,
  }) async {
    final start = DateTime(
        date.year, date.month, date.day, startTime.hour, startTime.minute);
    var end =
        DateTime(date.year, date.month, date.day, endTime.hour, endTime.minute);
    if (end.isBefore(start) || end.isAtSameMomentAs(start)) {
      end = end.add(const Duration(days: 1));
    }
    final assignment = _newAssignment(
      employeeId: employeeId,
      areaId: areaId,
      date: date,
      start: start,
      end: end,
      shiftTemplateId: shiftTemplateId,
      notes: notes,
    );
    final assignments = [...state.schedule!.assignments, assignment];
    await _mutateAssignments(assignments, assignment.id);
  }

  Future<void> updateAssignment(ScheduleAssignment updated) async {
    final assignments = state.schedule!.assignments
        .map((a) =>
            a.id == updated.id ? updated.copyWith(updatedBy: currentUserId) : a)
        .toList();
    await _mutateAssignments(assignments, updated.id);
  }

  Future<void> deleteAssignment(String id) async {
    final assignments =
        state.schedule!.assignments.where((a) => a.id != id).toList();
    final conflicts =
        Map<String, List<ScheduleConflict>>.from(state.conflictsByAssignment)
          ..remove(id);
    final overridden = Set<String>.from(state.overriddenAssignmentIds)
      ..remove(id);
    state = state.copyWith(
      schedule: state.schedule!.copyWith(assignments: assignments),
      conflictsByAssignment: conflicts,
      overriddenAssignmentIds: overridden,
      hasUnsavedChanges: true,
      clearSelectedAssignment: true,
    );
    _recomputeConflicts();
  }

  Future<void> duplicateAssignment(String id) async {
    final original =
        state.schedule!.assignments.where((a) => a.id == id).firstOrNull;
    if (original == null) return;
    final copy = original.copyWith(
      id: const Uuid().v4(),
      updatedBy: currentUserId,
    );
    final assignments = [...state.schedule!.assignments, copy];
    await _mutateAssignments(assignments, copy.id);
  }

  Future<void> moveAssignment(String id, DateTime newDate,
      {String? newEmployeeId}) async {
    final original =
        state.schedule!.assignments.where((a) => a.id == id).firstOrNull;
    if (original == null) return;
    final duration = original.duration;
    final start = DateTime(newDate.year, newDate.month, newDate.day,
        original.startDateTime.hour, original.startDateTime.minute);
    final end = start.add(duration);
    final moved = original.copyWith(
      employeeId: newEmployeeId ?? original.employeeId,
      scheduledDate: newDate,
      startDateTime: start,
      endDateTime: end,
      updatedBy: currentUserId,
    );
    final assignments =
        state.schedule!.assignments.map((a) => a.id == id ? moved : a).toList();
    await _mutateAssignments(assignments, id);
  }

  Future<void> splitShift(String id, TimeOfDay splitAt) async {
    final original =
        state.schedule!.assignments.where((a) => a.id == id).firstOrNull;
    if (original == null) return;
    var splitTime = DateTime(
        original.startDateTime.year,
        original.startDateTime.month,
        original.startDateTime.day,
        splitAt.hour,
        splitAt.minute);
    // Overnight shift: a split time earlier than the start is after midnight.
    if (!splitTime.isAfter(original.startDateTime)) {
      splitTime = splitTime.add(const Duration(days: 1));
    }
    if (splitTime.isBefore(original.startDateTime) ||
        splitTime.isAfter(original.endDateTime)) {
      return;
    }
    final first = original.copyWith(
      id: const Uuid().v4(),
      endDateTime: splitTime,
      updatedBy: currentUserId,
    );
    final second = original.copyWith(
      id: const Uuid().v4(),
      startDateTime: splitTime,
      updatedBy: currentUserId,
    );
    final assignments = state.schedule!.assignments
        .where((a) => a.id != id)
        .toList()
      ..addAll([first, second]);
    await _mutateAssignments(assignments, second.id);
    final overridden = Set<String>.from(state.overriddenAssignmentIds)
      ..remove(id);
    state = state.copyWith(overriddenAssignmentIds: overridden);
  }

  Future<void> copyDay(DateTime from, DateTime to) async {
    if (state.schedule == null) return;
    final fromAssignments = state.schedule!.assignments.where((a) =>
        a.scheduledDate.year == from.year &&
        a.scheduledDate.month == from.month &&
        a.scheduledDate.day == from.day);
    final newAssignments = <ScheduleAssignment>[];
    for (final a in fromAssignments) {
      final duration = a.duration;
      final start = DateTime(to.year, to.month, to.day, a.startDateTime.hour,
          a.startDateTime.minute);
      final end = start.add(duration);
      newAssignments.add(a.copyWith(
        id: const Uuid().v4(),
        scheduledDate: to,
        startDateTime: start,
        endDateTime: end,
        updatedBy: currentUserId,
      ));
    }
    final assignments = [...state.schedule!.assignments, ...newAssignments];
    await _mutateAssignments(assignments, null);
  }

  /// Removes every shift from the open week (not saved until saveDraft).
  /// Returns what was removed so the caller can offer Undo.
  List<ScheduleAssignment> clearWeek() {
    final schedule = state.schedule;
    if (schedule == null || schedule.assignments.isEmpty) return const [];
    final removed = schedule.assignments;
    state = state.copyWith(
        schedule: schedule.copyWith(assignments: []),
        hasUnsavedChanges: true,
        clearSelectedAssignment: true);
    _recomputeConflicts();
    return removed;
  }

  Future<void> copyPreviousWeek() async {
    final prevStart = state.weekStart.subtract(const Duration(days: 7));
    final prevSchedule = await repository.getScheduleByWeek(prevStart);
    if (prevSchedule == null || prevSchedule.assignments.isEmpty) return;
    final newAssignments = <ScheduleAssignment>[];
    for (final a in prevSchedule.assignments) {
      final offset = state.weekStart.difference(prevStart).inDays;
      final newDate = a.scheduledDate.add(Duration(days: offset));
      final newStart = DateTime(newDate.year, newDate.month, newDate.day,
          a.startDateTime.hour, a.startDateTime.minute);
      final duration = a.duration;
      newAssignments.add(a.copyWith(
        id: const Uuid().v4(),
        scheduledDate: newDate,
        startDateTime: newStart,
        endDateTime: newStart.add(duration),
        status: AssignmentStatus.draft,
        updatedBy: currentUserId,
      ));
    }
    // Replace (not append): copying a week must not duplicate shifts.
    await _mutateAssignments(newAssignments, null);
  }

  Future<void> bulkAssign({
    required List<String> employeeIds,
    required String areaId,
    required DateTime date,
    required TimeOfDay startTime,
    required TimeOfDay endTime,
    String? shiftTemplateId,
  }) async {
    final start = DateTime(
        date.year, date.month, date.day, startTime.hour, startTime.minute);
    var end =
        DateTime(date.year, date.month, date.day, endTime.hour, endTime.minute);
    if (end.isBefore(start) || end.isAtSameMomentAs(start)) {
      end = end.add(const Duration(days: 1));
    }
    final newOnes = employeeIds
        .map((eid) => _newAssignment(
              employeeId: eid,
              areaId: areaId,
              date: date,
              start: start,
              end: end,
              shiftTemplateId: shiftTemplateId,
            ))
        .toList();
    final assignments = [...state.schedule!.assignments, ...newOnes];
    await _mutateAssignments(assignments, null);
  }

  Future<void> bulkMove(List<String> assignmentIds, DateTime newDate,
      {String? newEmployeeId}) async {
    final assignments = state.schedule!.assignments.map((a) {
      if (!assignmentIds.contains(a.id)) return a;
      final duration = a.duration;
      final start = DateTime(newDate.year, newDate.month, newDate.day,
          a.startDateTime.hour, a.startDateTime.minute);
      return a.copyWith(
        employeeId: newEmployeeId ?? a.employeeId,
        scheduledDate: newDate,
        startDateTime: start,
        endDateTime: start.add(duration),
        updatedBy: currentUserId,
      );
    }).toList();
    await _mutateAssignments(assignments, null);
  }

  void overrideConflict(String assignmentId) {
    final overridden = Set<String>.from(state.overriddenAssignmentIds)
      ..add(assignmentId);
    final assignment = state.schedule!.assignments
        .where((a) => a.id == assignmentId)
        .firstOrNull;
    List<ScheduleAssignment>? newAssignments;
    if (assignment != null) {
      newAssignments = state.schedule!.assignments
          .map((a) => a.id == assignmentId
              ? a.copyWith(
                  status: AssignmentStatus.overridden, updatedBy: currentUserId)
              : a)
          .toList();
    }
    state = state.copyWith(
      overriddenAssignmentIds: overridden,
      schedule: newAssignments != null
          ? state.schedule!.copyWith(assignments: newAssignments)
          : state.schedule,
      hasUnsavedChanges: true,
    );
  }

  void selectAssignment(String? id) {
    final selected = id != null
        ? state.schedule!.assignments.where((a) => a.id == id).firstOrNull
        : null;
    state = state.copyWith(selectedAssignment: selected);
  }

  // ---- Persistence / lifecycle ----

  Future<void> saveDraft() async {
    if (state.schedule == null) return;
    try {
      if (state.isPublished) {
        // Never take a published week away from employees by saving: keep
        // the edits aside until "publish changes".
        await repository.savePendingEdits(state.schedule!);
        _saves++;
        _base = state.schedule!.assignments;
        state = state.copyWith(hasUnsavedChanges: false, pendingEdits: true);
        logAudit(firestore, 'save', 'schedule',
            state.schedule!.weekStartDate.toIso8601String().substring(0, 10));
        return;
      }
      final draft = state.schedule!.copyWith(status: ScheduleStatus.draft);
      final savedAt = await repository.saveSchedule(draft);
      _saves++;
      _base = draft.assignments;
      state = state.copyWith(
          schedule: draft.copyWith(updatedAt: savedAt),
          hasUnsavedChanges: false);
      logAudit(firestore, 'save', 'schedule',
          draft.weekStartDate.toIso8601String().substring(0, 10));
    } catch (_) {
      // The caller shows the problem; the editor and its edits stay as they
      // are so the admin can retry or reload-and-reapply.
      rethrow;
    }
  }

  List<ScheduleConflict> validateSchedule() {
    _recomputeConflicts();
    final all = <ScheduleConflict>[];
    for (final c in state.conflictsByAssignment.values) {
      all.addAll(c);
    }
    all.addAll(state.staffingConflicts);
    return all;
  }

  Future<void> publish() async {
    if (state.schedule == null) return;
    try {
      final published = state.schedule!.copyWith(
        status: ScheduleStatus.published,
        publishedAt: DateTime.now(),
        assignments: state.schedule!.assignments
            .map((a) => a.status == AssignmentStatus.overridden
                ? a
                : a.copyWith(status: AssignmentStatus.published))
            .toList(),
      );
      final savedAt = await repository.saveSchedule(published);
      _saves++;
      if (state.pendingEdits) await _discardPending(published.weekStartDate);
      _base = published.assignments;
      state = state.copyWith(
          schedule: published.copyWith(updatedAt: savedAt),
          hasUnsavedChanges: false,
          pendingEdits: false);
      logAudit(firestore, 'publish', 'schedule',
          published.weekStartDate.toIso8601String().substring(0, 10));
      unawaited(notifySchedulePublished(firestore, published));
      unawaited(_createAttendanceRecords(published));
    } catch (_) {
      rethrow;
    }
  }

  /// Employees see their attendance as soon as the week is published, not
  /// only after an admin happens to open the attendance page. Records that
  /// already exist (possibly with a check-in) are left untouched.
  Future<void> _createAttendanceRecords(WeeklySchedule published) async {
    try {
      final source = AttendanceRemoteDataSource(firestore: firestore);
      final from = published.weekStartDate.subtract(const Duration(days: 1));
      final to = published.weekStartDate.add(const Duration(days: 8));
      final existing = await source.existingAssignmentIds(from, to);
      final missing = [
        for (final a in published.assignments)
          if (!existing.contains(a.id))
            AttendanceRecord.planned(
              assignmentId: a.id,
              employeeId: a.employeeId,
              scheduledStart: a.startDateTime,
              scheduledEnd: a.endDateTime,
            ),
      ];
      if (missing.isNotEmpty) {
        await source.ensureRecordsForAssignments(missing);
      }
    } catch (_) {
      // Best effort: the admin attendance page syncs again on open.
    }
  }

  Future<void> _discardPending(DateTime weekStart) async {
    try {
      await repository.discardPendingEdits(weekStart);
    } catch (_) {
      // Harmless: the next load would show the old edits; publish again.
    }
  }

  Future<void> unpublish() async {
    if (state.schedule == null) return;
    try {
      final draft = state.schedule!.copyWith(
        status: ScheduleStatus.draft,
        clearPublishedAt: true,
        assignments: state.schedule!.assignments
            .map((a) => a.status == AssignmentStatus.published
                ? a.copyWith(status: AssignmentStatus.draft)
                : a)
            .toList(),
      );
      final savedAt = await repository.saveSchedule(draft);
      _saves++;
      if (state.pendingEdits) await _discardPending(draft.weekStartDate);
      _base = draft.assignments;
      state = state.copyWith(
          schedule: draft.copyWith(updatedAt: savedAt),
          hasUnsavedChanges: false,
          pendingEdits: false);
    } catch (_) {
      rethrow;
    }
  }

  Future<void> newVersion() async {
    if (state.schedule == null) return;
    try {
      // Keep the version being replaced so history is not lost.
      await repository.archiveScheduleVersion(state.schedule!);
      final next = state.schedule!.copyWith(
        version: state.schedule!.version + 1,
        status: ScheduleStatus.draft,
        clearPublishedAt: true,
        assignments: state.schedule!.assignments
            .map((a) => a.copyWith(
                  id: const Uuid().v4(),
                  status: AssignmentStatus.draft,
                  updatedBy: currentUserId,
                ))
            .toList(),
      );
      final savedAt = await repository.saveSchedule(next);
      _saves++;
      if (state.pendingEdits) await _discardPending(next.weekStartDate);
      _base = next.assignments;
      state = state.copyWith(
          schedule: next.copyWith(updatedAt: savedAt),
          hasUnsavedChanges: false,
          pendingEdits: false);
    } catch (_) {
      rethrow;
    }
  }

  Future<void> saveAsTemplate(String name) async {
    if (state.schedule == null) return;
    await repository.saveScheduleTemplate(state.schedule!, name);
  }

  Future<void> applyTemplate(WeeklySchedule template) async {
    if (state.schedule == null) return;
    final offset = state.weekStart
        .difference(DateTimeUtils.getStartOfWeek(template.weekStartDate))
        .inDays;
    final newOnes = template.assignments.map((a) {
      final newDate = a.scheduledDate.add(Duration(days: offset));
      final start = DateTime(newDate.year, newDate.month, newDate.day,
          a.startDateTime.hour, a.startDateTime.minute);
      final duration = a.duration;
      return a.copyWith(
        id: const Uuid().v4(),
        scheduledDate: newDate,
        startDateTime: start,
        endDateTime: start.add(duration),
        status: AssignmentStatus.draft,
        updatedBy: currentUserId,
      );
    }).toList();
    // Replace (not append): applying a template must not duplicate shifts.
    await _mutateAssignments(newOnes, null);
  }

  // ---- Smart generation ----

  /// Runs the smart generator for the current week and replaces the in-memory
  /// schedule with the produced DRAFT. Never publishes.
  Future<GenerationResult?> generateSchedule() async {
    if (state.schedule == null) return null;
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final templates = await _fetchShiftTemplates();
      final employees = await _fetchEmployees();
      // Overridden (admin-locked) assignments are treated as fixed inputs;
      // the generator fills the remaining requirements around them.
      final fixed = state.schedule!.assignments
          .where((a) => a.status == AssignmentStatus.overridden)
          .toList();
      final generator = ScheduleGenerator(
        settings:
            state.settings ?? SystemSettings.defaults(updatedBy: currentUserId),
        employees: employees,
        areas: state.areas,
        requirements: state.staffingRequirements,
        shiftTemplates: templates,
        availabilities: state.availabilities,
        leaves: state.leaves,
        fixedAssignments: fixed,
        weekStart: state.weekStart,
        createdBy: currentUserId,
      );
      final result = generator.generate();
      // Keep the week's identity: its status (a published week stays
      // published until "publish changes") and the loaded updatedAt used for
      // conflict detection.
      final draft = result.draft.copyWith(
        id: state.schedule!.id,
        version: state.schedule!.version,
        status: state.schedule!.status,
        publishedAt: state.schedule!.publishedAt,
        updatedAt: state.schedule!.updatedAt,
      );
      state = state.copyWith(
        isLoading: false,
        employees: employees,
        schedule: draft,
        hasUnsavedChanges: true,
        clearSelectedAssignment: true,
        overriddenAssignmentIds: {},
      );
      _recomputeConflicts();
      return result;
    } catch (_) {
      state = state.copyWith(isLoading: false);
      rethrow;
    }
  }

  // ---- Smart builder ----

  ScheduleGenerator _plannerFor({
    required List<Employee> employees,
    List<ScheduleAssignment> fixed = const [],
  }) {
    return ScheduleGenerator(
      settings:
          state.settings ?? SystemSettings.defaults(updatedBy: currentUserId),
      employees: employees,
      areas: state.areas,
      requirements: state.staffingRequirements,
      shiftTemplates: state.shiftTemplates,
      availabilities: state.availabilities,
      leaves: state.leaves,
      fixedAssignments: fixed,
      weekStart: state.weekStart,
      createdBy: currentUserId,
    );
  }

  /// Computes a plan for the current week WITHOUT touching the draft, so the
  /// manager can look at it before accepting.
  ///
  /// [keepExisting]: treat every current shift as fixed and only fill gaps.
  /// Otherwise only admin-locked (overridden) shifts survive.
  /// [excludedEmployeeIds]: people who must not receive new shifts this week.
  GenerationResult? previewPlan({
    required bool keepExisting,
    Set<String> excludedEmployeeIds = const {},
  }) {
    final schedule = state.schedule;
    if (schedule == null) return null;
    final fixed = schedule.assignments
        .where((a) => keepExisting || a.status == AssignmentStatus.overridden)
        .toList();
    final pool = state.employees
        .where((e) => !excludedEmployeeIds.contains(e.id))
        .toList();
    final result = _plannerFor(employees: pool, fixed: fixed).generate();
    return GenerationResult(
      draft: result.draft.copyWith(id: schedule.id, version: schedule.version),
      coverageReport: result.coverageReport,
      conflicts: result.conflicts,
      staffingConflicts: result.staffingConflicts,
      warnings: result.warnings,
      unfilled: result.unfilled,
      employeeStats: result.employeeStats,
      isFullyValid: result.isFullyValid,
    );
  }

  /// Accepts a previewed plan into the in-memory draft (not saved yet).
  void applyPlan(GenerationResult plan) {
    adoptProposedAssignments(plan.draft.assignments);
  }

  /// Restores an earlier list of shifts (used by Undo after applying a plan).
  void restoreAssignments(List<ScheduleAssignment> assignments) {
    adoptProposedAssignments(assignments);
  }

  // ---- Drag and drop ----

  /// Why [employeeId] cannot take [start]-[end] in [areaId], or null when every
  /// hard rule allows it. Shifts listed in [ignoreAssignmentIds] are treated as
  /// absent (the shift being moved, or both halves of a swap).
  AssignBlocker? blockerFor(
    String employeeId,
    String areaId,
    DateTime start,
    DateTime end, {
    Set<String> ignoreAssignmentIds = const {},
  }) {
    final schedule = state.schedule;
    final employee =
        state.employees.where((e) => e.id == employeeId).firstOrNull;
    if (schedule == null || employee == null) return AssignBlocker.inactive;
    final working = schedule.assignments
        .where((a) => !ignoreAssignmentIds.contains(a.id))
        .toList();
    return _plannerFor(employees: state.employees)
        .blockerForWindow(employee, start, end, areaId, working);
  }

  /// Places [employeeId] on a concrete window (a dropped employee).
  Future<void> placeShift({
    required String employeeId,
    required String areaId,
    required DateTime start,
    required DateTime end,
    String? shiftTemplateId,
  }) async {
    final schedule = state.schedule;
    if (schedule == null) return;
    final day = DateTime(start.year, start.month, start.day);
    final assignment = _newAssignment(
      employeeId: employeeId,
      areaId: areaId,
      date: day,
      start: start,
      end: end,
      shiftTemplateId: shiftTemplateId,
    );
    await _mutateAssignments(
        [...schedule.assignments, assignment], assignment.id);
  }

  /// Moves an existing shift to another area / window (a dropped shift).
  Future<void> relocateAssignment(
    String id, {
    required String areaId,
    required DateTime start,
    required DateTime end,
    String? shiftTemplateId,
  }) async {
    final schedule = state.schedule;
    if (schedule == null) return;
    final day = DateTime(start.year, start.month, start.day);
    final updated = schedule.assignments.map((a) {
      if (a.id != id) return a;
      return a.copyWith(
        areaId: areaId,
        scheduledDate: day,
        startDateTime: start,
        endDateTime: end,
        shiftTemplateId: shiftTemplateId,
        updatedBy: currentUserId,
      );
    }).toList();
    await _mutateAssignments(updated, id);
  }

  /// Gives a shift to another person, on a new window (week table drag).
  Future<void> moveToEmployee(
    String id, {
    required String employeeId,
    required DateTime start,
    required DateTime end,
  }) async {
    final schedule = state.schedule;
    if (schedule == null) return;
    final day = DateTime(start.year, start.month, start.day);
    final updated = schedule.assignments.map((a) {
      if (a.id != id) return a;
      return a.copyWith(
        employeeId: employeeId,
        scheduledDate: day,
        startDateTime: start,
        endDateTime: end,
        updatedBy: currentUserId,
      );
    }).toList();
    await _mutateAssignments(updated, id);
  }

  /// Why the two shifts cannot swap owners, or null when they can.
  AssignBlocker? swapBlocker(String idA, String idB) {
    final schedule = state.schedule;
    if (schedule == null) return AssignBlocker.inactive;
    final a = schedule.assignments.where((x) => x.id == idA).firstOrNull;
    final b = schedule.assignments.where((x) => x.id == idB).firstOrNull;
    if (a == null || b == null) return AssignBlocker.inactive;
    final ignore = {idA, idB};
    return blockerFor(a.employeeId, b.areaId, b.startDateTime, b.endDateTime,
            ignoreAssignmentIds: ignore) ??
        blockerFor(b.employeeId, a.areaId, a.startDateTime, a.endDateTime,
            ignoreAssignmentIds: ignore);
  }

  /// Gives each shift to the other shift's employee.
  Future<void> swapAssignmentOwners(String idA, String idB) async {
    final schedule = state.schedule;
    if (schedule == null) return;
    final a = schedule.assignments.where((x) => x.id == idA).firstOrNull;
    final b = schedule.assignments.where((x) => x.id == idB).firstOrNull;
    if (a == null || b == null) return;
    final updated = schedule.assignments.map((x) {
      if (x.id == idA) {
        return x.copyWith(employeeId: b.employeeId, updatedBy: currentUserId);
      }
      if (x.id == idB) {
        return x.copyWith(employeeId: a.employeeId, updatedBy: currentUserId);
      }
      return x;
    }).toList();
    await _mutateAssignments(updated, null);
  }

  /// Best people for one gap, best first. Only eligible people are returned.
  List<GapCandidate> suggestForGap(ScheduleGap gap, {int limit = 5}) {
    final schedule = state.schedule;
    if (schedule == null) return const [];
    return _plannerFor(employees: state.employees).rankCandidates(
      gap.areaId,
      gap.start,
      gap.end,
      schedule.assignments,
      limit: limit,
    );
  }

  Future<List<ShiftTemplateEntity>> _fetchShiftTemplates() async {
    final snapshot = await firestore.collection('shiftTemplates').getLive();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      return ShiftTemplateEntity(
        templateId: data['templateId'] as String? ?? doc.id,
        name: data['name'] as String? ?? '',
        startMinute: data['startMinute'] as int? ?? 480,
        durationMinutes: data['durationMinutes'] as int? ?? 420,
        isNightShift: data['isNightShift'] as bool? ?? false,
        colorValue: data['colorValue'] as int? ?? 0xFF2196F3,
        isActive: data['isActive'] as bool? ?? true,
        createdAt: data['createdAt'] != null
            ? (data['createdAt'] as Timestamp).toDate()
            : DateTime.now(),
        updatedAt: data['updatedAt'] != null
            ? (data['updatedAt'] as Timestamp).toDate()
            : DateTime.now(),
      );
    }).toList();
  }

  /// Applies admin-approved assistant changes to the in-memory DRAFT.
  /// Persistence still goes through saveDraft/publish - never direct writes.
  void adoptProposedAssignments(List<ScheduleAssignment> assignments) {
    if (state.schedule == null) return;
    final updated =
        state.schedule!.copyWith(assignments: List.from(assignments));
    state = state.copyWith(
      schedule: updated,
      hasUnsavedChanges: true,
      clearSelectedAssignment: true,
    );
    _recomputeConflicts();
  }

  void changeWeek(int direction) {
    final newStart = state.weekStart.add(Duration(days: 7 * direction));
    loadWeek(newStart);
  }

  // ---- Employee eligibility helpers for the Builder UI ----

  String getShiftGroupLabel(ShiftTemplateEntity template) {
    if (template.isNightShift) return 'Night';
    if (template.startMinute < 720) return 'Morning';
    if (template.startMinute < 1080) return 'Evening';
    return 'Night';
  }

  double getEmployeeWeeklyHours(String employeeId) {
    if (state.schedule == null) return 0;
    return state.schedule!.getWeeklyHoursForEmployee(employeeId);
  }

  List<ScheduleAssignment> getEmployeeAssignmentsForDay(
      String employeeId, DateTime day) {
    if (state.schedule == null) return const [];
    return state.schedule!.assignments.where((a) {
      if (a.employeeId != employeeId) return false;
      return a.scheduledDate.year == day.year &&
          a.scheduledDate.month == day.month &&
          a.scheduledDate.day == day.day;
    }).toList();
  }

  LeaveRequest? getLeaveRequestForEmployeeOnDay(
      String employeeId, DateTime day) {
    for (final leave in state.leaves) {
      if (leave.employeeId != employeeId) continue;
      if (leave.status != LeaveStatus.approved &&
          leave.status != LeaveStatus.pending) {
        continue;
      }
      final leaveStart = DateTime(leave.startDateTime.year,
          leave.startDateTime.month, leave.startDateTime.day);
      final leaveEnd = DateTime(leave.endDateTime.year, leave.endDateTime.month,
          leave.endDateTime.day);
      final target = DateTime(day.year, day.month, day.day);
      if (target.isAfter(leaveStart.subtract(const Duration(days: 1))) &&
          target.isBefore(leaveEnd.add(const Duration(days: 1)))) {
        return leave;
      }
    }
    return null;
  }

  bool isEmployeeAvailable(String employeeId, DateTime start, DateTime end) {
    for (final block in state.availabilities) {
      if (block.employeeId != employeeId || block.isAvailable) continue;
      if (block.overlaps(start, end)) return false;
    }
    return true;
  }

  bool hasShiftConflict(String employeeId, DateTime start, DateTime end,
      {String? excludeAssignmentId}) {
    if (state.schedule == null) return false;
    final mine = state.schedule!.assignments.where((a) {
      if (a.employeeId != employeeId) return false;
      if (excludeAssignmentId != null && a.id == excludeAssignmentId) {
        return false;
      }
      return start.isBefore(a.endDateTime) && a.startDateTime.isBefore(end);
    }).toList();
    return mine.isNotEmpty;
  }

  bool isEmployeeAllowedInArea(String employeeId, String areaId) {
    final employee =
        state.employees.where((e) => e.id == employeeId).firstOrNull;
    if (employee == null) return false;
    return employee.isAllowedInArea(areaId);
  }

  /// Returns a map of employeeId -> list of reasons why they are unsuitable
  /// for the given slot.
  Map<String, List<String>> getUnsuitableReasons(
      String areaId, DateTime day, ShiftTemplateEntity template) {
    final reasons = <String, List<String>>{};
    final start = DateTime(day.year, day.month, day.day,
        template.startMinute ~/ 60, template.startMinute % 60);
    final end = start.add(Duration(minutes: template.durationMinutes));
    final settings =
        state.settings ?? SystemSettings.defaults(updatedBy: currentUserId);

    for (final e in state.employees) {
      final r = <String>[];

      // Already assigned this day.
      if (getEmployeeAssignmentsForDay(e.id, day).isNotEmpty) {
        r.add('alreadyAssigned');
      }

      // Area permission.
      if (!isEmployeeAllowedInArea(e.id, areaId)) {
        r.add('notAllowed');
      }

      // Leave.
      final leave = getLeaveRequestForEmployeeOnDay(e.id, day);
      if (leave != null) {
        r.add('leave');
      }

      // Availability.
      if (!isEmployeeAvailable(e.id, start, end)) {
        r.add('unavailable');
      }

      // Shift conflict.
      if (hasShiftConflict(e.id, start, end)) {
        r.add('conflict');
      }

      // Overloaded.
      final hours = getEmployeeWeeklyHours(e.id);
      final limit =
          e.maxWeeklyHours > 0 ? e.maxWeeklyHours : settings.maxWeeklyHours;
      if (hours >= limit - 0.01) {
        r.add('overloaded');
      }

      if (r.isNotEmpty) {
        reasons[e.id] = r;
      }
    }
    return reasons;
  }
}

/// True when both dates fall on the same calendar day (week starts).
bool sameWeek(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;
