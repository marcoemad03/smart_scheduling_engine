import 'package:flutter/foundation.dart';
import 'package:reception_workforce_scheduler/features/shifts/domain/entities/shift_template.dart';
import 'package:reception_workforce_scheduler/features/staffing/domain/entities/staffing_requirement.dart';

/// Headcount per weekday (index 0 = Monday .. 6 = Sunday) for one
/// area + shift pair. This is the model the planner grid edits.
typedef WeekCounts = List<int>;

String gridKey(String areaId, String templateId) => '$areaId|$templateId';

const kMaxHeadcount = 50;

/// Folds stored rules into one 7-day row per area/shift pair. An "every day"
/// rule (dayOfWeek 0) fills all days; a day-specific rule overrides it.
Map<String, WeekCounts> gridFromRules(List<StaffingRequirementEntity> rules) {
  final out = <String, WeekCounts>{};
  // Every-day rules first so day rules can override them.
  final ordered = [...rules]..sort(
      (a, b) => (a.dayOfWeek == 0 ? 0 : 1).compareTo(b.dayOfWeek == 0 ? 0 : 1));
  for (final r in ordered) {
    final row = out.putIfAbsent(
        gridKey(r.areaId, r.shiftTemplateId), () => List.filled(7, 0));
    if (r.dayOfWeek == 0) {
      for (var i = 0; i < 7; i++) {
        row[i] = r.requiredCount;
      }
    } else if (r.dayOfWeek >= 1 && r.dayOfWeek <= 7) {
      row[r.dayOfWeek - 1] = r.requiredCount;
    }
  }
  return out;
}

/// The rules that represent [counts] with the fewest documents: one every-day
/// rule when all seven days match, otherwise one rule per non-zero day.
List<StaffingRequirementEntity> rulesForCounts(
    String areaId, String templateId, WeekCounts counts) {
  StaffingRequirementEntity make(int day, int n) => StaffingRequirementEntity(
        requirementId: 'grid_${areaId}_${templateId}_$day',
        areaId: areaId,
        dayOfWeek: day,
        shiftTemplateId: templateId,
        requiredCount: n,
      );
  if (counts.every((c) => c == counts.first)) {
    return counts.first > 0 ? [make(0, counts.first)] : const [];
  }
  return [
    for (var i = 0; i < 7; i++)
      if (counts[i] > 0) make(i + 1, counts[i]),
  ];
}

/// Hours of work per week the grid asks for.
double weeklyDemandHours(
  Map<String, WeekCounts> grid,
  Map<String, ShiftTemplateEntity> templates,
  Set<String> activeAreaIds,
) {
  var hours = 0.0;
  grid.forEach((key, row) {
    final parts = key.split('|');
    final t = templates[parts[1]];
    if (t == null || !t.isActive || !activeAreaIds.contains(parts[0])) return;
    hours += row.fold<int>(0, (s, c) => s + c) * t.durationMinutes / 60;
  });
  return hours;
}

/// Shifts a person has to be found for in a week (headcount summed).
int weeklySlots(Map<String, WeekCounts> grid, Set<String> areaIds) {
  var n = 0;
  grid.forEach((key, row) {
    if (areaIds.contains(key.split('|').first)) {
      n += row.fold<int>(0, (s, c) => s + c);
    }
  });
  return n;
}

bool sameCounts(WeekCounts a, WeekCounts b) => listEquals(a, b);
