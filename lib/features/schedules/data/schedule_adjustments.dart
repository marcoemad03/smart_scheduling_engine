import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reception_workforce_scheduler/core/providers.dart';
import 'package:reception_workforce_scheduler/core/session_providers.dart';
import 'package:reception_workforce_scheduler/core/utils/date_time_utils.dart';
import 'package:reception_workforce_scheduler/features/availability/domain/entities/availability_block.dart';
import 'package:reception_workforce_scheduler/features/employees/domain/entities/employee.dart';
import 'package:reception_workforce_scheduler/features/leaves/data/leaves_repository.dart';
import 'package:reception_workforce_scheduler/features/leaves/domain/entities/leave_request.dart';
import 'package:reception_workforce_scheduler/features/schedules/data/datasources/schedule_remote_datasource.dart';
import 'package:reception_workforce_scheduler/features/schedules/data/models/schedule_assignment_model.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/entities/schedule_entities.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/services/schedule_changes.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/services/schedule_generator.dart';
import 'package:reception_workforce_scheduler/features/settings/domain/entities/system_settings.dart';

/// One of the employee's shifts that a decision changes, with who could
/// take it instead.
class AffectedShift {
  final ScheduleAssignment shift;
  final List<GapCandidate> options;
  const AffectedShift(this.shift, this.options);
}

/// What the manager needs to decide a swap: the shift, who can take it, and
/// whether the colleague the employee asked for is free.
class SwapPlan {
  final ScheduleAssignment? shift;
  final List<GapCandidate> options;
  final AssignBlocker? requestedBlocker;
  const SwapPlan(this.shift, this.options, this.requestedBlocker);
}

/// Everything the rules need to judge one week.
class _WeekContext {
  final List<Employee> employees;
  final SystemSettings settings;
  final List<AvailabilityBlock> availabilities;
  final List<LeaveRequest> leaves;
  const _WeekContext(
      this.employees, this.settings, this.availabilities, this.leaves);
}

/// Applies leave and swap decisions to the saved weeks, so the schedule
/// employees see always matches what the manager approved.
///
/// Every change runs in a transaction on the week (and on its unpublished
/// edits, if any) and bumps `updatedAt`, so an editor that is open at the
/// same moment notices and re-applies its own edits on top.
class ScheduleAdjustments {
  ScheduleAdjustments(this.db, {required this.actorId});

  final FirebaseFirestore db;
  final String actorId;

  static String _docId(DateTime weekStart) =>
      '${weekStart.year}-${weekStart.month}-${weekStart.day}';

  DocumentReference<Map<String, dynamic>> _weekRef(DateTime weekStart) =>
      db.collection('weeklySchedules').doc(_docId(weekStart));

  /// Weeks whose shifts can touch [from]..[to] (a night shift can start the
  /// day before).
  static List<DateTime> weeksFor(DateTime from, DateTime to) {
    final weeks = <DateTime>[];
    var w =
        DateTimeUtils.getStartOfWeek(from.subtract(const Duration(days: 1)));
    final last = DateTimeUtils.getStartOfWeek(to);
    while (!w.isAfter(last)) {
      weeks.add(w);
      w = DateTime(w.year, w.month, w.day + 7);
    }
    return weeks;
  }

  static List<Map<String, dynamic>> _maps(Map<String, dynamic>? doc) => [
        for (final a in (doc?['assignments'] as List? ?? const []))
          if (a is Map) Map<String, dynamic>.from(a)
      ];

  static List<ScheduleAssignment> _shifts(List<Map<String, dynamic>> maps) =>
      [for (final m in maps) ScheduleAssignmentModel.fromJson(m).toDomain()];

  /// The week as the manager is editing it: the unpublished edits when there
  /// are some, otherwise the saved week.
  Future<List<ScheduleAssignment>> _weekShifts(DateTime weekStart) async {
    const server = GetOptions(source: Source.server);
    final ref = _weekRef(weekStart);
    final pending = await ref.collection('pending').doc('edits').get(server);
    if (pending.exists) return _shifts(_maps(pending.data()));
    final doc = await ref.get(server);
    return _shifts(_maps(doc.data()));
  }

  Future<_WeekContext> _context(DateTime weekStart) async {
    final employees = (await db.collection('employees').get())
        .docs
        .map((d) => Employee.fromMap(d.id, d.data()))
        .toList();
    final s = await db.collection('systemSettings').doc('default').get();
    final settings = s.exists
        ? SystemSettings.fromMap(s.id, s.data()!)
        : SystemSettings.defaults();
    final from = weekStart.subtract(const Duration(days: 1));
    final to = weekStart.add(const Duration(days: 8));
    final availabilities = (await db.collection('availability').get())
        .docs
        .map((d) {
          final x = d.data();
          return AvailabilityBlock(
            availabilityId: x['availabilityId'] as String? ?? d.id,
            employeeId: x['employeeId'] as String? ?? '',
            startDateTime: (x['startDateTime'] as Timestamp).toDate(),
            endDateTime: (x['endDateTime'] as Timestamp).toDate(),
            isAvailable: x['isAvailable'] as bool? ?? true,
            isRecurring: x['isRecurring'] as bool? ?? false,
            recurrenceDays:
                (x['recurrenceDays'] as List?)?.cast<int>() ?? const [],
            createdAt: DateTime.now(),
          );
        })
        .where((b) =>
            b.isRecurring ||
            (b.startDateTime.isBefore(to) && b.endDateTime.isAfter(from)))
        .toList();
    final leaves = (await db
            .collection('leaveRequests')
            .where('endDateTime',
                isGreaterThanOrEqualTo: Timestamp.fromDate(from))
            .get())
        .docs
        .map((d) => LeaveRemoteDataSource.fromDoc(d.id, d.data()))
        .where((l) =>
            l.status == LeaveStatus.approved && l.startDateTime.isBefore(to))
        .toList();
    return _WeekContext(employees, settings, availabilities, leaves);
  }

  // ───────────────────────────── leaves ─────────────────────────────

  /// The employee's shifts during the leave, each with possible replacements.
  Future<List<AffectedShift>> shiftsDuringLeave(LeaveRequest leave) async {
    final out = <AffectedShift>[];
    for (final weekStart in weeksFor(leave.startDateTime, leave.endDateTime)) {
      final week = await _weekShifts(weekStart);
      final hit = shiftsOverlapping(
          week, leave.employeeId, leave.startDateTime, leave.endDateTime);
      if (hit.isEmpty) continue;
      final ctx = await _context(weekStart);
      for (final shift in hit) {
        out.add(AffectedShift(
          shift,
          colleaguesFor(
            shift: shift,
            employees: ctx.employees,
            week: week,
            settings: ctx.settings,
            availabilities: ctx.availabilities,
            leaves: [...ctx.leaves, leave],
            limit: 5,
          ),
        ));
      }
    }
    return out;
  }

  /// Takes the employee's shifts during the leave off the schedule. A shift
  /// listed in [replacements] goes to that colleague instead; the others are
  /// removed and show up as gaps in the week. Returns how many were removed
  /// (not handed over).
  Future<int> applyLeave(
    LeaveRequest leave, {
    Map<String, String> replacements = const {},
  }) async {
    var removed = 0;
    final moved = <String, String>{};
    final gone = <String>[];
    for (final weekStart in weeksFor(leave.startDateTime, leave.endDateTime)) {
      await _changeWeek(weekStart, (list) {
        final out = <Map<String, dynamic>>[];
        for (final m in list) {
          final a = ScheduleAssignmentModel.fromJson(m).toDomain();
          final hit = a.employeeId == leave.employeeId &&
              a.startDateTime.isBefore(leave.endDateTime) &&
              leave.startDateTime.isBefore(a.endDateTime);
          if (!hit) {
            out.add(m);
            continue;
          }
          final to = replacements[a.id];
          if (to != null && to.isNotEmpty) {
            out.add(_reassigned(m, to));
            moved[a.id] = to;
          } else {
            gone.add(a.id);
          }
        }
        return out;
      });
    }
    removed = gone.toSet().length;
    await _syncAttendance(removed: gone.toSet(), moved: moved);
    return removed;
  }

  // ───────────────────────────── swaps ─────────────────────────────

  Future<(ScheduleAssignment, List<ScheduleAssignment>)?> _findShift(
      String assignmentId, DateTime shiftStart) async {
    for (final weekStart in weeksFor(shiftStart, shiftStart)) {
      final week = await _weekShifts(weekStart);
      for (final a in week) {
        if (a.id == assignmentId) return (a, week);
      }
    }
    return null;
  }

  /// The shift a swap is about and who can take it.
  Future<SwapPlan> planSwap({
    required String assignmentId,
    required DateTime shiftStart,
    String requestedEmployeeId = '',
  }) async {
    final found = await _findShift(assignmentId, shiftStart);
    if (found == null) return const SwapPlan(null, [], null);
    final (shift, week) = found;
    final ctx =
        await _context(DateTimeUtils.getStartOfWeek(shift.startDateTime));
    final options = colleaguesFor(
      shift: shift,
      employees: ctx.employees,
      week: week,
      settings: ctx.settings,
      availabilities: ctx.availabilities,
      leaves: ctx.leaves,
    );
    AssignBlocker? requested;
    final asked =
        ctx.employees.where((e) => e.id == requestedEmployeeId).firstOrNull;
    if (asked != null) {
      requested = blockerFor(
        employee: asked,
        shift: shift,
        week: week,
        settings: ctx.settings,
        availabilities: ctx.availabilities,
        leaves: ctx.leaves,
      );
    }
    return SwapPlan(shift, options, requested);
  }

  /// Hands the shift over to [toEmployeeId]. Fails with [StateError] when the
  /// shift no longer exists.
  Future<void> moveShift({
    required String assignmentId,
    required DateTime shiftStart,
    required String toEmployeeId,
  }) async {
    var found = false;
    for (final weekStart in weeksFor(shiftStart, shiftStart)) {
      await _changeWeek(
          weekStart,
          (list) => [
                for (final m in list)
                  if (m['assignmentId'] == assignmentId)
                    () {
                      found = true;
                      return _reassigned(m, toEmployeeId);
                    }()
                  else
                    m
              ]);
      if (found) break;
    }
    if (!found) throw StateError('shift-not-found');
    await _syncAttendance(
        removed: const {}, moved: {assignmentId: toEmployeeId});
  }

  // ─────────────────────────── employees ───────────────────────────

  /// Takes every shift of [employeeId] off all weeks (and their unpublished
  /// edits), the same safe way as the other changes (F16). Returns how many
  /// shifts were removed.
  Future<int> removeEmployeeShifts(String employeeId) async {
    bool mine(Map<String, dynamic> m) => m['employeeId'] == employeeId;
    final gone = <String>{};
    var removed = 0;
    final snap = await db.collection('weeklySchedules').get();
    for (final doc in snap.docs) {
      final pending =
          await doc.reference.collection('pending').doc('edits').get();
      final inWeek = _maps(doc.data()).where(mine).toList();
      final inEdits = _maps(pending.data()).where(mine).toList();
      if (inWeek.isEmpty && inEdits.isEmpty) continue;
      await _changeDoc(
          doc.reference,
          (list) => [
                for (final m in list)
                  if (!mine(m)) m
              ]);
      removed +=
          inWeek.length > inEdits.length ? inWeek.length : inEdits.length;
      for (final m in [...inWeek, ...inEdits]) {
        final id = m['assignmentId'] as String? ?? '';
        if (id.isNotEmpty) gone.add(id);
      }
    }
    await _syncAttendance(removed: gone, moved: const {});
    return removed;
  }

  // ───────────────────────────── helpers ─────────────────────────────

  Map<String, dynamic> _reassigned(Map<String, dynamic> m, String to) => {
        ...m,
        'employeeId': to,
        'updatedBy': actorId,
        'updatedAt': Timestamp.now(),
      };

  /// Applies [change] to the week and to its unpublished edits together.
  Future<void> _changeWeek(
    DateTime weekStart,
    List<Map<String, dynamic>> Function(List<Map<String, dynamic>>) change,
  ) =>
      _changeDoc(_weekRef(weekStart), change);

  Future<void> _changeDoc(
    DocumentReference<Map<String, dynamic>> ref,
    List<Map<String, dynamic>> Function(List<Map<String, dynamic>>) change,
  ) async {
    final pendingRef = ref.collection('pending').doc('edits');
    bool same(List<Map<String, dynamic>> a, List<Map<String, dynamic>> b) =>
        a.length == b.length &&
        [for (var i = 0; i < a.length; i++) identical(a[i], b[i])]
            .every((x) => x);

    if (ScheduleRemoteDataSource.transactionsCrash) {
      const server = GetOptions(source: Source.server);
      final doc = await ref.get(server);
      if (!doc.exists) return;
      final before = _maps(doc.data());
      final after = change(before);
      if (!same(before, after)) {
        await ref.update(
            {'assignments': after, 'updatedAt': FieldValue.serverTimestamp()});
      }
      final p = await pendingRef.get(server);
      if (p.exists) {
        final pb = _maps(p.data());
        final pa = change(pb);
        if (!same(pb, pa)) {
          await pendingRef.update(
              {'assignments': pa, 'updatedAt': FieldValue.serverTimestamp()});
        }
      }
      return;
    }
    await db.runTransaction<void>((tx) async {
      final doc = await tx.get(ref);
      final p = await tx.get(pendingRef);
      if (!doc.exists) return;
      final before = _maps(doc.data());
      final after = change(before);
      if (!same(before, after)) {
        tx.update(ref,
            {'assignments': after, 'updatedAt': FieldValue.serverTimestamp()});
      }
      if (p.exists) {
        final pb = _maps(p.data());
        final pa = change(pb);
        if (!same(pb, pa)) {
          tx.update(pendingRef,
              {'assignments': pa, 'updatedAt': FieldValue.serverTimestamp()});
        }
      }
    });
  }

  /// Planned attendance follows the schedule; records with a check-in are
  /// history and stay as they are.
  Future<void> _syncAttendance({
    required Set<String> removed,
    required Map<String, String> moved,
  }) async {
    for (final id in {...removed, ...moved.keys}) {
      try {
        final ref = db.collection('attendance').doc('att-$id');
        final doc = await ref.get();
        if (!doc.exists || doc.data()?['actualCheckIn'] != null) continue;
        if (removed.contains(id)) {
          await ref.delete();
        } else {
          await ref.update({'employeeId': moved[id]});
        }
      } catch (_) {
        // Best effort: the attendance page syncs from the schedule again.
      }
    }
  }
}

final scheduleAdjustmentsProvider = Provider<ScheduleAdjustments>((ref) {
  ref.watch(authEpochProvider);
  final uid = ref.watch(currentUidProvider);
  return ScheduleAdjustments(ref.watch(firebaseFirestoreProvider),
      actorId: uid.isEmpty ? 'admin' : uid);
});
