import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart' show TimeOfDay;
import 'package:flutter_test/flutter_test.dart';
import 'package:reception_workforce_scheduler/core/constants/enums.dart';
import 'package:reception_workforce_scheduler/core/errors/app_error.dart';
import 'package:reception_workforce_scheduler/core/utils/date_time_utils.dart';
import 'package:reception_workforce_scheduler/features/schedules/data/datasources/schedule_remote_datasource.dart';
import 'package:reception_workforce_scheduler/features/schedules/data/models/weekly_schedule_model.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/entities/schedule_entities.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/repositories/schedule_repository.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/services/schedule_merge.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/viewmodels/scheduler_view_model.dart';

final _week = DateTimeUtils.getStartOfWeek(DateTime(2026, 12, 14));

ScheduleAssignment _a(String id, String emp, {int day = 0, int hour = 7}) {
  final start = _week.add(Duration(days: day, hours: hour));
  return ScheduleAssignment(
    id: id,
    employeeId: emp,
    areaId: 'front',
    startDateTime: start,
    endDateTime: start.add(const Duration(hours: 8)),
    scheduledDate: DateTime(start.year, start.month, start.day),
    createdBy: 'admin',
    updatedBy: 'admin',
  );
}

WeeklySchedule _schedule(List<ScheduleAssignment> a,
        {ScheduleStatus status = ScheduleStatus.draft, DateTime? updatedAt}) =>
    WeeklySchedule(
      id: 'w',
      weekStartDate: _week,
      weekEndDate: _week.add(const Duration(days: 6)),
      version: 1,
      status: status,
      createdBy: 'admin',
      updatedAt: updatedAt,
      assignments: a,
    );

/// A repository whose first save is refused as a conflict.
class _ConflictRepo implements ScheduleRepository {
  _ConflictRepo(this.latest);
  WeeklySchedule latest;
  var refuse = true;
  final saved = <WeeklySchedule>[];

  @override
  Future<DateTime?> saveSchedule(WeeklySchedule schedule) async {
    if (refuse &&
        schedule.updatedAt != null &&
        latest.updatedAt!.isAfter(schedule.updatedAt!)) {
      throw const ScheduleConflictException();
    }
    saved.add(schedule);
    latest = schedule.copyWith(updatedAt: DateTime(2027));
    return latest.updatedAt;
  }

  @override
  Future<WeeklySchedule?> getScheduleByWeek(DateTime weekStart) async => latest;

  @override
  Future<WeeklySchedule?> getPendingEdits(DateTime weekStart) async => null;

  @override
  Future<({WeeklySchedule? week, WeeklySchedule? pending})> getLatest(
          DateTime weekStart) async =>
      (week: latest, pending: null);

  @override
  Future<void> discardPendingEdits(DateTime weekStart) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Vm extends SchedulerViewModel {
  _Vm(ScheduleRepository repo)
      : super(
            repository: repo,
            firestore: FakeFirebaseFirestore(),
            currentUserId: 'admin');
}

void main() {
  group('mergeScheduleEdits', () {
    test('keeps the other side and re-applies my adds, edits and removals', () {
      final base = [_a('1', 'sara'), _a('2', 'tamer'), _a('3', 'mona')];
      // Me: removed 2, moved 3 to the afternoon, added 4.
      final local = [
        _a('1', 'sara'),
        _a('3', 'mona', hour: 15),
        _a('4', 'ali')
      ];
      // Them: removed 1 (a leave was approved), added 5.
      final remote = [_a('2', 'tamer'), _a('3', 'mona'), _a('5', 'omar')];

      final r = mergeScheduleEdits(base: base, local: local, remote: remote);
      final ids = r.assignments.map((a) => a.id).toSet();
      expect(ids, {'3', '4', '5'});
      expect(
          r.assignments.firstWhere((a) => a.id == '3').startDateTime.hour, 15);
      expect(r.applied, 3);
      expect(r.overlapping, 0);
    });

    test('counts shifts both sides changed and keeps mine', () {
      final base = [_a('1', 'sara')];
      final local = [_a('1', 'sara', hour: 15)];
      final remote = [_a('1', 'sara', day: 2)];
      final r = mergeScheduleEdits(base: base, local: local, remote: remote);
      expect(r.overlapping, 1);
      expect(r.assignments.single.startDateTime.hour, 15);
    });

    test('status and timestamps alone are not a change', () {
      final base = [_a('1', 'sara')];
      final local = [base.first.copyWith(status: AssignmentStatus.published)];
      final remote = <ScheduleAssignment>[];
      final r = mergeScheduleEdits(base: base, local: local, remote: remote);
      expect(r.applied, 0);
      expect(r.assignments, isEmpty, reason: 'their removal stands');
    });
  });

  group('conflict path', () {
    test('a refused publish leaves the editor usable; reload re-applies edits',
        () async {
      final loaded = DateTime(2026, 12, 1);
      final repo = _ConflictRepo(_schedule([_a('1', 'sara')],
          status: ScheduleStatus.published, updatedAt: loaded));
      final vm = _Vm(repo);
      await vm.loadWeek(_week);
      expect(vm.state.schedule!.assignments.single.id, '1');

      // I add a shift; meanwhile someone else removes Sara's shift.
      await vm.addAssignment(
          employeeId: 'tamer',
          areaId: 'front',
          date: _week.add(const Duration(days: 1)),
          startTime: const TimeOfDay(hour: 7, minute: 0),
          endTime: const TimeOfDay(hour: 15, minute: 0));
      final mine = vm.state.schedule!.assignments.last.id;
      repo.latest = _schedule([_a('9', 'omar', day: 3)],
          status: ScheduleStatus.published, updatedAt: DateTime(2026, 12, 2));

      await expectLater(
          vm.publish(), throwsA(isA<ScheduleConflictException>()));
      expect(vm.state.error, isNull, reason: 'the editor must not be stuck');
      expect(vm.state.hasUnsavedChanges, isTrue);

      final applied = await vm.reloadAndReapply();
      expect(applied, 1);
      expect(
          vm.state.schedule!.assignments.map((a) => a.id).toSet(), {mine, '9'});
      expect(vm.state.schedule!.updatedAt, DateTime(2026, 12, 2));

      await vm.publish();
      expect(
          repo.saved.single.assignments.map((a) => a.id).toSet(), {mine, '9'});
      expect(vm.state.isPublished, isTrue);
    });

    test('classifyError understands boxed and Firebase errors', () {
      expect(classifyError(const ScheduleConflictException()),
          AppErrorKind.conflict);
      expect(classifyError(_Boxed(const ScheduleConflictException())),
          AppErrorKind.conflict);
      expect(
          classifyError(FirebaseException(
              plugin: 'cloud_firestore', code: 'permission-denied')),
          AppErrorKind.permission);
      expect(
          classifyError(FirebaseException(
              plugin: 'cloud_firestore', code: 'unavailable')),
          AppErrorKind.offline);
      expect(classifyError(StateError('x')), AppErrorKind.unknown);
    });

    test('saveSchedule refuses to overwrite a newer week', () async {
      final db = FakeFirebaseFirestore();
      final source = ScheduleRemoteDataSource(firestore: db);
      await db.collection('weeklySchedules').doc('2026-12-12').set({
        ...WeeklyScheduleModel.fromDomain(_schedule(const [])).toJson(),
        'updatedAt': Timestamp.fromDate(DateTime(2026, 12, 5)),
      });
      final stale = WeeklyScheduleModel.fromDomain(
          _schedule(const [], updatedAt: DateTime(2026, 12, 1)));
      await expectLater(source.saveSchedule(stale),
          throwsA(isA<ScheduleConflictException>()));

      final fresh = WeeklyScheduleModel.fromDomain(
          _schedule(const [], updatedAt: DateTime(2026, 12, 5)));
      await source.saveSchedule(fresh);
    });

    test('isRemoteNewer allows clock rounding and new weeks', () {
      final t = DateTime(2026, 12, 1, 10);
      expect(
          ScheduleRemoteDataSource.isRemoteNewer(
              remote: t.add(const Duration(seconds: 1)),
              loaded: t,
              exists: true),
          isFalse);
      expect(
          ScheduleRemoteDataSource.isRemoteNewer(
              remote: t.add(const Duration(minutes: 1)),
              loaded: t,
              exists: true),
          isTrue);
      expect(
          ScheduleRemoteDataSource.isRemoteNewer(
              remote: null, loaded: t, exists: false),
          isFalse);
    });
  });
}

/// Mimics the web's boxed error that keeps the original under `error`.
class _Boxed {
  _Boxed(this.error);
  final Object error;
  @override
  String toString() => 'Error: Dart exception thrown from converted Future.';
}
