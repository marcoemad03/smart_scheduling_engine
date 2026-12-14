import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reception_workforce_scheduler/core/constants/enums.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/services/conflict_detector.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/viewmodels/scheduler_view_model.dart';
import 'package:reception_workforce_scheduler/features/settings/data/system_settings_repository.dart';
import 'package:reception_workforce_scheduler/features/settings/domain/entities/system_settings.dart';

ScheduleConflict _c(String id, ConflictSeverity s) => ScheduleConflict(
      id: id,
      type: ConflictType.dailyHoursExceeded,
      severity: s,
      message: id,
    );

void main() {
  test('must-fix list: errors once each, kept shifts and notes left out', () {
    final shared = _c('pair', ConflictSeverity.error);
    final state = SchedulerState(
      weekStart: DateTime(2030),
      conflictsByAssignment: {
        'a': [shared, _c('note', ConflictSeverity.warning)],
        'b': [shared],
        'kept': [_c('kept-error', ConflictSeverity.error)],
      },
      overriddenAssignmentIds: const {'kept'},
      staffingConflicts: [_c('short', ConflictSeverity.error)],
    );
    expect(state.mustFix.map((c) => c.id), ['pair', 'short']);
  });

  test('saving the settings keeps the daily rules', () async {
    final db = FakeFirebaseFirestore();
    final vm = SystemSettingsViewModel(
        SystemSettingsRemoteDataSource(firestore: db), 'boss');
    await vm.save(SystemSettings(
      settingsId: 'default',
      maxWeeklyHours: 48,
      workingHoursStart: 480,
      workingHoursEnd: 1320,
      allowCustomSchedules: true,
      enableAttendanceTracking: true,
      timezone: 'Africa/Cairo',
      weekStartDay: 6,
      maxDailyHours: 10,
      minRestHours: 9,
      allowDoubleShifts: true,
      baseDailyHours: 7.5,
      blockPublishWithErrors: true,
      updatedAt: DateTime(2030),
      updatedBy: '',
    ));
    final d =
        (await db.collection('systemSettings').doc('default').get()).data()!;
    final back = SystemSettings.fromMap('default', d);
    expect(back.maxDailyHours, 10);
    expect(back.minRestHours, 9);
    expect(back.allowDoubleShifts, isTrue);
    expect(back.baseDailyHours, 7.5);
    expect(back.blockPublishWithErrors, isTrue);
  });
}
