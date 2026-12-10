import 'package:flutter_test/flutter_test.dart';
import 'package:reception_workforce_scheduler/features/employees/domain/entities/employee.dart';
import 'package:reception_workforce_scheduler/features/insights/domain/fairness.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/entities/schedule_entities.dart';
import 'package:reception_workforce_scheduler/features/staffing/domain/entities/staffing_requirement.dart';

Employee _e(String id, {double max = 40, bool active = true, String? first}) =>
    Employee(
      id: id,
      firstName: first ?? id,
      lastName: '',
      email: '',
      phone: '',
      hireDate: DateTime(2026),
      maxWeeklyHours: max,
      isActive: active,
    );

ScheduleAssignment _a(String who, DateTime start, {int hours = 8}) =>
    ScheduleAssignment(
      id: '$who$start',
      employeeId: who,
      areaId: 'a',
      startDateTime: start,
      endDateTime: start.add(Duration(hours: hours)),
      scheduledDate: DateTime(start.year, start.month, start.day),
      createdBy: 'x',
      updatedBy: 'x',
    );

void main() {
  // Monday 2026-11-02.
  final monday = DateTime(2026, 11, 2);

  test('counts hours, nights, weekends and per-week overtime', () {
    final loads = computeLoads(
      assignments: [
        _a('m', DateTime(2026, 11, 2, 8), hours: 12),
        _a('m', DateTime(2026, 11, 6, 23)), // Friday night
        _a('m', DateTime(2026, 11, 9, 8)), // next week
      ],
      employees: [_e('m', max: 16), _e('z'), _e('gone', active: false)],
      weekendDays: {DateTime.friday},
      firstWeekStart: monday,
    );
    expect(loads.map((p) => p.employeeId), ['m', 'z']);
    final m = loads.first;
    expect(m.hours, 28);
    expect(m.shifts, 3);
    expect(m.nights, 1);
    expect(m.weekends, 1);
    // Week 1: 20h against 16h; week 2: 8h, no overtime.
    expect(m.overtimeHours, 4);
  });

  test('fairness is 100 for equal shares and lower when uneven', () {
    expect(fairnessScore([5, 5, 5]), 100);
    expect(fairnessScore([10, 0]), 0);
    expect(fairnessScore([6, 4]), 80);
    expect(fairnessScore([0, 0]), isNull);
    expect(fairnessScore([3]), isNull);
  });

  test('coverage counts gaps even when another slot is overstaffed', () {
    ResolvedRequirement need(String area, int count) => ResolvedRequirement(
          requirementId: area,
          areaId: area,
          dayOfWeek: DateTime.monday,
          requiredCount: count,
          shiftTemplateId: 't',
          templateName: 'Morning',
          startMinute: 480,
          endMinute: 960,
        );
    final result = weeklyCoverage(
      assignments: [
        _a('x', DateTime(2026, 11, 2, 8)),
        _a('y', DateTime(2026, 11, 2, 8)),
      ],
      requirements: [need('a', 1), need('b', 1)],
      firstWeekStart: monday,
      weeks: 2,
    );
    expect(result.map((w) => w.percent), [50, 0]);
  });

  test('the shift list is sorted and uses names', () {
    final tsv = shiftsToTsv(
      assignments: [
        _a('m', DateTime(2026, 11, 3, 8)),
        _a('m', DateTime(2026, 11, 2, 22)),
      ],
      employeeNames: {'m': 'Mona'},
      areaNames: {'a': 'ER'},
      header: ['Date', 'Start', 'End', 'Area', 'Name'],
    );
    expect(tsv.split('\n')[1], '2026-11-02\t22:00\t06:00\tER\tMona');
  });

  test('the Excel export cannot smuggle a formula', () {
    final tsv = loadsToTsv(
      computeLoads(
        assignments: const [],
        employees: [_e('1', first: '=HYPERLINK("x")')],
        weekendDays: const {},
        firstWeekStart: monday,
      ),
      ['Name'],
    );
    expect(tsv.split('\n')[1].startsWith("'="), isTrue);
  });
}
