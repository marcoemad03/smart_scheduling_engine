import 'dart:async';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reception_workforce_scheduler/core/constants/enums.dart';
import 'package:reception_workforce_scheduler/core/utils/date_time_utils.dart';
import 'package:reception_workforce_scheduler/features/schedules/data/datasources/schedule_remote_datasource.dart';
import 'package:reception_workforce_scheduler/features/schedules/data/repositories_impl/schedule_repository_impl.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/entities/schedule_entities.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/repositories/schedule_repository.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/viewmodels/scheduler_view_model.dart';

final _week = DateTimeUtils.getStartOfWeek(DateTime(2026, 12, 14));

ScheduleAssignment _a(String id) {
  final start = _week.add(const Duration(hours: 7));
  return ScheduleAssignment(
    id: id,
    employeeId: 'sara',
    areaId: 'front',
    startDateTime: start,
    endDateTime: start.add(const Duration(hours: 8)),
    scheduledDate: DateTime(start.year, start.month, start.day),
    createdBy: 'admin',
    updatedBy: 'admin',
  );
}

void main() {
  test('save, publish, unpublish and publish again in one editor', () async {
    final db = FakeFirebaseFirestore();
    final repo = ScheduleRepositoryImpl(
        remoteDataSource: ScheduleRemoteDataSource(firestore: db));
    final vm = SchedulerViewModel(
        repository: repo, firestore: db, currentUserId: 'admin');
    vm.state = SchedulerState(
      weekStart: _week,
      schedule: WeeklySchedule(
        id: 'w',
        weekStartDate: _week,
        weekEndDate: _week.add(const Duration(days: 6)),
        version: 1,
        status: ScheduleStatus.draft,
        createdBy: 'admin',
        assignments: [_a('1')],
      ),
      hasUnsavedChanges: true,
    );

    await vm.saveDraft();
    await Future<void>.delayed(const Duration(milliseconds: 2100));
    await vm.publish();
    await Future<void>.delayed(const Duration(milliseconds: 2100));
    await vm.unpublish();
    await Future<void>.delayed(const Duration(milliseconds: 2100));
    await vm.publish();
    expect(vm.state.isPublished, isTrue);
  });

  test('a slow load that ends after a publish keeps the newer copy', () async {
    final old = DateTime(2026, 12, 1);
    final repo = _SlowRepo(_week_(old));
    final vm = SchedulerViewModel(
        repository: repo,
        firestore: FakeFirebaseFirestore(),
        currentUserId: 'admin');
    vm.state = SchedulerState(weekStart: _week, schedule: _week_(old));

    final load = vm.loadWeek(_week); // waits on the repository
    await vm.publish();
    final publishedAt = vm.state.schedule!.updatedAt;
    repo.release.complete();
    await load;

    expect(vm.state.isPublished, isTrue);
    expect(vm.state.schedule!.updatedAt, publishedAt,
        reason: 'the old copy would make the next save look like a conflict');
    expect(vm.state.isLoading, isFalse);
  });
}

WeeklySchedule _week_(DateTime updatedAt) => WeeklySchedule(
      id: 'w',
      weekStartDate: _week,
      weekEndDate: _week.add(const Duration(days: 6)),
      version: 1,
      status: ScheduleStatus.draft,
      createdBy: 'admin',
      updatedAt: updatedAt,
      assignments: [_a('1')],
    );

class _SlowRepo implements ScheduleRepository {
  _SlowRepo(this.stored);
  final WeeklySchedule stored;
  final release = Completer<void>();

  @override
  Future<WeeklySchedule?> getScheduleByWeek(DateTime weekStart) async {
    await release.future;
    return stored;
  }

  @override
  Future<DateTime?> saveSchedule(WeeklySchedule schedule) async =>
      DateTime(2026, 12, 10);

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}
