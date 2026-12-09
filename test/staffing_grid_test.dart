import 'package:flutter_test/flutter_test.dart';
import 'package:reception_workforce_scheduler/features/staffing/domain/entities/staffing_requirement.dart';
import 'package:reception_workforce_scheduler/features/staffing/domain/staffing_grid.dart';

StaffingRequirementEntity _r(int day, int n, {String id = 'x'}) =>
    StaffingRequirementEntity(
        requirementId: '$id$day',
        areaId: 'a',
        dayOfWeek: day,
        shiftTemplateId: 't',
        requiredCount: n);

void main() {
  test('an every-day rule fills the week, a day rule overrides it', () {
    final g = gridFromRules([_r(3, 5), _r(0, 2)]);
    expect(g[gridKey('a', 't')], [2, 2, 5, 2, 2, 2, 2]);
  });

  test('seven equal days become one every-day rule', () {
    final rules = rulesForCounts('a', 't', List.filled(7, 3));
    expect(rules, hasLength(1));
    expect(rules.single.dayOfWeek, 0);
    expect(rules.single.requiredCount, 3);
  });

  test('uneven days become one rule per non-zero day', () {
    final rules = rulesForCounts('a', 't', [1, 0, 2, 0, 0, 0, 0]);
    expect(rules.map((r) => r.dayOfWeek), [1, 3]);
  });

  test('an all-zero row stores nothing', () {
    expect(rulesForCounts('a', 't', List.filled(7, 0)), isEmpty);
  });

  test('rules written from a row read back to the same row', () {
    final row = [2, 2, 0, 3, 3, 0, 1];
    final back = gridFromRules(rulesForCounts('a', 't', row));
    expect(back[gridKey('a', 't')], row);
  });
}
