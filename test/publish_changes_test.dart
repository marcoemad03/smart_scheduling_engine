import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reception_workforce_scheduler/core/constants/enums.dart';
import 'package:reception_workforce_scheduler/core/utils/date_time_utils.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/entities/schedule_entities.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/repositories/schedule_repository.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/viewmodels/scheduler_view_model.dart';

/// Records what the view model asks the repository to do.
class _Repo implements ScheduleRepository {
  final saved = <WeeklySchedule>[];
  final pendingSaved = <WeeklySchedule>[];
  var discarded = 0;

  @override
  Future<DateTime?> saveSchedule(WeeklySchedule schedule) async {
    saved.add(schedule);
    return DateTime(2026);
  }

  @override
  Future<void> savePendingEdits(WeeklySchedule schedule) async =>
      pendingSaved.add(schedule);

  @override
  Future<void> discardPendingEdits(DateTime weekStart) async => discarded++;

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Vm extends SchedulerViewModel {
  _Vm(_Repo repo, SchedulerState seed)
      : super(
            repository: repo,
            firestore: FakeFirebaseFirestore(),
            currentUserId: 'admin') {
    state = seed;
  }
}

final _week = DateTimeUtils.getStartOfWeek(DateTime(2026, 12, 14));

WeeklySchedule _schedule(ScheduleStatus status) => WeeklySchedule(
      id: 'w',
      weekStartDate: _week,
      weekEndDate: _week.add(const Duration(days: 6)),
      version: 1,
      status: status,
      createdBy: 'admin',
      assignments: const [],
    );

void main() {
  test('saving edits to a published week keeps it published for employees',
      () async {
    final repo = _Repo();
    final vm = _Vm(
        repo,
        SchedulerState(
            weekStart: _week,
            schedule: _schedule(ScheduleStatus.published),
            hasUnsavedChanges: true));

    expect(vm.state.hasUnpublishedEdits, isTrue);
    await vm.saveDraft();

    expect(repo.saved, isEmpty, reason: 'the live week must not be touched');
    expect(repo.pendingSaved, hasLength(1));
    expect(vm.state.isPublished, isTrue);
    expect(vm.state.pendingEdits, isTrue);
    expect(vm.state.hasUnpublishedEdits, isTrue);
  });

  test('publishing the changes updates the live week and clears the edits',
      () async {
    final repo = _Repo();
    final vm = _Vm(
        repo,
        SchedulerState(
            weekStart: _week,
            schedule: _schedule(ScheduleStatus.published),
            pendingEdits: true));

    await vm.publish();

    expect(repo.saved.single.status, ScheduleStatus.published);
    expect(repo.discarded, 1);
    expect(vm.state.hasUnpublishedEdits, isFalse);
  });

  test('a draft week is still saved as a draft', () async {
    final repo = _Repo();
    final vm = _Vm(
        repo,
        SchedulerState(
            weekStart: _week,
            schedule: _schedule(ScheduleStatus.draft),
            hasUnsavedChanges: true));

    await vm.saveDraft();

    expect(repo.saved.single.status, ScheduleStatus.draft);
    expect(repo.pendingSaved, isEmpty);
    expect(vm.state.hasUnpublishedEdits, isFalse);
  });
}
