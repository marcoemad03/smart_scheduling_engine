import 'package:flutter_test/flutter_test.dart';
import 'package:reception_workforce_scheduler/core/constants/enums.dart';
import 'package:reception_workforce_scheduler/core/theme/app_theme.dart';
import 'package:reception_workforce_scheduler/features/areas/domain/entities/reception_area.dart';
import 'package:reception_workforce_scheduler/features/employees/domain/entities/employee.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/entities/schedule_entities.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/services/gap_finder.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/services/schedule_generator.dart';
import 'package:reception_workforce_scheduler/features/settings/domain/entities/system_settings.dart';
import 'package:reception_workforce_scheduler/features/shifts/domain/entities/shift_template.dart';
import 'package:reception_workforce_scheduler/features/staffing/domain/entities/staffing_requirement.dart';

Employee _emp(String id, {double maxHours = 48}) => Employee(
      id: id,
      firstName: 'Emp',
      lastName: id,
      email: '$id@x.com',
      phone: '',
      hireDate: DateTime(2020),
      maxWeeklyHours: maxHours,
      preferredAreaIds: const [],
      isActive: true,
    );

final _area = ReceptionArea(
  areaId: 'a',
  name: 'a',
  description: '',
  orderIndex: 1,
  isActive: true,
);

final _template = ShiftTemplateEntity(
  templateId: 't',
  name: 'Morning',
  startMinute: 480,
  durationMinutes: 480,
  isNightShift: false,
  colorValue: 0xFF000000,
  isActive: true,
  createdAt: DateTime(2020),
  updatedAt: DateTime(2020),
);

// Monday to Wednesday, 2 people each morning.
final _requirements = [
  for (final d in [1, 2, 3])
    StaffingRequirementEntity(
      requirementId: 'r$d',
      areaId: 'a',
      dayOfWeek: d,
      shiftTemplateId: 't',
      requiredCount: 2,
    ),
];

SystemSettings _settings() => SystemSettings(
      settingsId: 'default',
      maxWeeklyHours: 48,
      minRestPeriodMinutes: 480,
      workingHoursStart: 0,
      workingHoursEnd: 1440,
      allowCustomSchedules: true,
      enableAttendanceTracking: false,
      timezone: 'UTC',
      weekStartDay: 1,
      maxConsecutiveWorkingDays: 6,
      updatedAt: DateTime(2024),
      updatedBy: 'test',
    );

DateTime _monday() {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day - (now.weekday - 1));
}

ScheduleGenerator _gen(List<Employee> people,
        {List<ScheduleAssignment> fixed = const []}) =>
    ScheduleGenerator(
      settings: _settings(),
      employees: people,
      areas: [_area],
      requirements: _requirements,
      shiftTemplates: [_template],
      weekStart: _monday(),
      createdBy: 'test',
      fixedAssignments: fixed,
    );

ScheduleAssignment _shift(String emp, DateTime day) => ScheduleAssignment(
      id: 's-$emp-${day.day}',
      employeeId: emp,
      areaId: 'a',
      scheduledDate: day,
      startDateTime: day.add(const Duration(hours: 8)),
      endDateTime: day.add(const Duration(hours: 16)),
      shiftTemplateId: 't',
      status: AssignmentStatus.draft,
      createdBy: 'test',
      updatedBy: 'test',
    );

void main() {
  test('app font is Cairo', () {
    expect(AppTheme.light.textTheme.bodyMedium?.fontFamily, 'Cairo');
    expect(AppTheme.dark.textTheme.titleLarge?.fontFamily, 'Cairo');
  });

  group('findGaps', () {
    test('lists understaffed intervals in calendar order', () {
      // One person can only fill one slot per day: the rest are gaps.
      final partial = _gen([_emp('e1')]).generate();
      final gaps = findGaps(partial.coverageReport);
      expect(gaps, isNotEmpty);
      for (var i = 1; i < gaps.length; i++) {
        expect(gaps[i].date.compareTo(gaps[i - 1].date), greaterThanOrEqualTo(0));
      }
      expect(gaps.every((g) => g.missing > 0), isTrue);
      expect(gaps.first.start.hour, 8);
      expect(gaps.first.end.hour, 16);
    });

    test('is empty when everything is covered', () {
      final result = _gen([_emp('e1'), _emp('e2')]).generate();
      expect(findGaps(result.coverageReport), isEmpty);
    });
  });

  group('plan modes', () {
    test('fill-gaps keeps every existing shift', () {
      final monday = _monday();
      final existing = [_shift('e1', monday), _shift('e2', monday)];
      final result =
          _gen([_emp('e1'), _emp('e2'), _emp('e3')], fixed: existing).generate();
      final ids = result.draft.assignments.map((a) => a.id).toSet();
      for (final s in existing) {
        expect(ids, contains(s.id));
      }
      // Monday was already full, so nothing extra lands on Monday.
      final mondayCount = result.draft.assignments
          .where((a) => a.scheduledDate == monday)
          .length;
      expect(mondayCount, 2);
    });

    test('an excluded person never receives a shift', () {
      final people = [_emp('e1'), _emp('e2'), _emp('e3')];
      final pool = people.where((e) => e.id != 'e3').toList();
      final result = _gen(pool).generate();
      expect(result.draft.assignments.any((a) => a.employeeId == 'e3'), isFalse);
    });
  });

  group('rankCandidates', () {
    test('returns only eligible people, fairest first', () {
      final monday = _monday();
      final gen = _gen([_emp('e1'), _emp('e2'), _emp('e3')]);
      // e1 already carries Monday and Tuesday, so e2/e3 should rank ahead.
      final working = [
        _shift('e1', monday),
        _shift('e1', monday.add(const Duration(days: 1))),
      ];
      final wed = monday.add(const Duration(days: 2));
      final ranked = gen.rankCandidates(
        'a',
        wed.add(const Duration(hours: 8)),
        wed.add(const Duration(hours: 16)),
        working,
      );
      expect(ranked, isNotEmpty);
      expect(ranked.first.employee.id, isNot('e1'));
      expect(ranked.last.employee.id, 'e1');
    });

    test('excludes someone already working that window', () {
      final monday = _monday();
      final gen = _gen([_emp('e1'), _emp('e2')]);
      final ranked = gen.rankCandidates(
        'a',
        monday.add(const Duration(hours: 8)),
        monday.add(const Duration(hours: 16)),
        [_shift('e1', monday)],
      );
      expect(ranked.map((c) => c.employee.id), ['e2']);
    });

    test('excludes someone who would pass their weekly limit', () {
      final monday = _monday();
      final gen = _gen([_emp('e1', maxHours: 8), _emp('e2')]);
      final tue = monday.add(const Duration(days: 1));
      final ranked = gen.rankCandidates(
        'a',
        tue.add(const Duration(hours: 8)),
        tue.add(const Duration(hours: 16)),
        [_shift('e1', monday)],
      );
      expect(ranked.map((c) => c.employee.id), ['e2']);
    });
  });
}
