import 'package:flutter_test/flutter_test.dart';
import 'package:reception_workforce_scheduler/features/areas/domain/entities/reception_area.dart';
import 'package:reception_workforce_scheduler/features/employees/domain/entities/employee.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/entities/schedule_entities.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/services/schedule_generator.dart';
import 'package:reception_workforce_scheduler/features/settings/domain/entities/system_settings.dart';
import 'package:reception_workforce_scheduler/features/setup/domain/reception_preset.dart';
import 'package:reception_workforce_scheduler/features/shifts/domain/entities/shift_template.dart';
import 'package:reception_workforce_scheduler/features/shifts/domain/work_periods.dart';
import 'package:reception_workforce_scheduler/features/staffing/domain/entities/staffing_requirement.dart';

ShiftTemplateEntity _t(String id, int startHour, int hours) =>
    ShiftTemplateEntity(
      templateId: id,
      name: id,
      startMinute: startHour * 60,
      durationMinutes: hours * 60,
      isNightShift: startHour >= 20,
      colorValue: 0,
      isActive: true,
      createdAt: DateTime(2020),
      updatedAt: DateTime(2020),
    );

// The reception's parts of the day and its usual shifts.
final morning = _t('morning', 8, 7); // 08-15
final evening = _t('evening', 15, 7); // 15-22
final night = _t('night', 22, 10); // 22-08
final t8to3 = _t('8-3', 8, 7);
final t8to10 = _t('8-10', 8, 14); // 08-22
final t8to8 = _t('8-8', 8, 12); // 08-20
final t8pmTo8 = _t('20-8', 20, 12); // 20-08
final templates = [morning, evening, night, t8to3, t8to10, t8to8, t8pmTo8];

Employee _emp(String id,
        {bool auto = true,
        Map<String, String> home = const {},
        List<String> usual = const [],
        double maxHours = 80}) =>
    Employee(
      id: id,
      firstName: id,
      lastName: '',
      email: '$id@x.com',
      phone: '',
      hireDate: DateTime(2020),
      maxWeeklyHours: maxHours,
      isActive: true,
      autoSchedule: auto,
      homeAreas: home,
      usualShiftIds: usual,
    );

StaffingRequirementEntity _need(String area, ShiftTemplateEntity t, int n) =>
    StaffingRequirementEntity(
      requirementId: '$area-${t.templateId}',
      areaId: area,
      dayOfWeek: 1,
      shiftTemplateId: t.templateId,
      requiredCount: n,
    );

ReceptionArea _area(String id) => ReceptionArea(
    areaId: id, name: id, description: '', orderIndex: 1, isActive: true);

DateTime _monday() {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day - (now.weekday - 1));
}

GenerationResult _run(
        List<Employee> people, List<StaffingRequirementEntity> needs,
        {SystemSettings? settings}) =>
    ScheduleGenerator(
      settings: settings ?? SystemSettings.defaults(),
      employees: people,
      areas: [_area('booking'), _area('switch'), _area('ops')],
      requirements: needs,
      shiftTemplates: templates,
      weekStart: _monday(),
      createdBy: 'test',
    ).generate();

String _hours(ScheduleAssignment a) =>
    '${a.areaId} ${a.startDateTime.hour}-${a.endDateTime.hour}';

void main() {
  test('the manager is never placed automatically', () {
    final r = _run([
      _emp('irene', auto: false),
    ], [
      _need('booking', morning, 1),
    ]);
    expect(r.draft.assignments, isEmpty);
    expect(r.unfilled.single.missing, 1);
  });

  test('one 8-10 shift fills the morning and the evening', () {
    final r = _run([
      _emp('long', usual: ['8-10']),
    ], [
      _need('booking', morning, 1),
      _need('booking', evening, 1),
    ]);
    expect(r.draft.assignments.map(_hours), ['booking 8-22']);
    expect(r.coverageReport.totalMissing, 0);
  });

  test('a long shift is split where the fixed place changes', () {
    final r = _run([
      _emp('split',
          usual: ['8-10'], home: {'morning': 'booking', 'evening': 'switch'}),
    ], [
      _need('booking', morning, 1),
      _need('switch', evening, 1),
    ]);
    final shifts = r.draft.assignments.map(_hours).toList()..sort();
    expect(shifts, ['booking 8-15', 'switch 15-22']);
    expect(r.coverageReport.totalMissing, 0);
  });

  test('someone who only works 8-3 is not given an evening', () {
    final r = _run([
      _emp('early', usual: ['8-3']),
    ], [
      _need('booking', evening, 1),
    ]);
    expect(r.draft.assignments, isEmpty);
  });

  test('8-8 counts for the evening (covers more than half)', () {
    final r = _run([
      _emp('twelve', usual: ['8-8']),
    ], [
      _need('booking', morning, 1),
      _need('booking', evening, 1),
    ]);
    expect(r.draft.assignments.map(_hours), ['booking 8-20']);
    expect(r.coverageReport.totalMissing, 0);
  });

  test('fixed people go to their place before others', () {
    final r = _run([
      _emp('anyone'),
      _emp('switchFixed', home: {'morning': 'switch'}),
    ], [
      _need('switch', morning, 1),
    ]);
    expect(r.draft.assignments.single.employeeId, 'switchFixed');
  });

  test('doubles allowed: a day shift can be followed by a night shift', () {
    final r = _run([
      _emp('both', usual: ['8-8', '20-8']),
    ], [
      _need('booking', morning, 1),
      _need('ops', night, 1),
    ],
        settings: SystemSettings(
          settingsId: 'default',
          maxWeeklyHours: 48,
          workingHoursStart: 480,
          workingHoursEnd: 1320,
          allowCustomSchedules: true,
          enableAttendanceTracking: false,
          timezone: 'UTC',
          weekStartDay: 6,
          allowDoubleShifts: true,
          updatedAt: DateTime(2026),
          updatedBy: '',
        ));
    final shifts = r.draft.assignments.map(_hours).toList()..sort();
    expect(shifts, ['booking 8-20', 'ops 20-8']);
  });

  test('F10/F29: by default nobody works a day and a night back to back', () {
    final r = _run([
      _emp('both', usual: ['8-8', '20-8']),
    ], [
      _need('booking', morning, 1),
      _need('ops', night, 1),
    ]);
    expect(r.draft.assignments, hasLength(1),
        reason: 'a 24-hour double is not allowed');
    expect(r.unfilled, isNotEmpty);
  });

  test('parts of the day are cut at 08, 15 and 22', () {
    final pieces = splitByPeriod(20 * 60, 14 * 60) // 8pm to 10am
        .map((p) =>
            '${p.period.name} ${p.startMinute ~/ 60}-${p.endMinute ~/ 60}')
        .toList();
    expect(pieces, ['evening 20-22', 'night 22-32', 'morning 32-34']);
  });

  test('reception setup finds places by loose names and adds missing shifts',
      () {
    final areas = [
      for (final n in [
        'شباك',
        'الطوارئ',
        'عمليات',
        'مراجعة',
        'صيدليه',
        'موافقات',
        'سويتش',
        'شركات'
      ])
        ReceptionArea(
            areaId: n, name: n, description: '', orderIndex: 1, isActive: true),
    ];
    final plan = planReception(areas, [morning, evening, night, t8to8]);
    expect(plan.missingPlaces, isEmpty);
    expect(plan.places.map((p) => p.$1.name),
        containsAll(['شباك', 'الطوارئ', 'مراجعة']));
    expect(plan.places.any((p) => p.$1.name == 'شركات'), isFalse);
    final booking = plan.places.firstWhere((p) => p.$1.name == 'شباك').$2;
    expect([booking.morning, booking.evening, booking.night], [6, 3, 0]);
    final er = plan.places.firstWhere((p) => p.$1.name == 'الطوارئ').$2;
    expect(er.night, 1);
    // Plain shifts exist; 8-8 exists; the other four long shifts are added.
    expect(plan.shiftsToCreate.length, 4);
    expect(plan.periodTemplates.values.every((t) => t != null), isTrue);
  });
}
