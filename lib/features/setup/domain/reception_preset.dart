import 'package:reception_workforce_scheduler/features/areas/domain/entities/reception_area.dart';
import 'package:reception_workforce_scheduler/features/shifts/domain/entities/shift_template.dart';
import 'package:reception_workforce_scheduler/features/shifts/domain/work_periods.dart';

/// A shift the reception works.
class PresetShift {
  final String name;
  final int startMinute;
  final int durationMinutes;
  final int colorValue;
  const PresetShift(
      this.name, this.startMinute, this.durationMinutes, this.colorValue);

  bool get isNight => startMinute >= 20 * 60;

  bool matches(ShiftTemplateEntity t) =>
      t.startMinute % 1440 == startMinute &&
      t.durationMinutes == durationMinutes;
}

/// How many people a place needs in each part of the day.
class PresetNeed {
  /// Names the place may have (compared loosely, see [normalizeAreaName]).
  final List<String> names;
  final int morning;
  final int evening;
  final int night;
  const PresetNeed(this.names, this.morning, this.evening, this.night);

  int countFor(WorkPeriod p) => switch (p) {
        WorkPeriod.morning => morning,
        WorkPeriod.evening => evening,
        WorkPeriod.night => night,
      };
}

/// The three plain shifts, one per part of the day. Staffing numbers are
/// kept on these.
const kPeriodShifts = {
  WorkPeriod.morning: PresetShift('صباحي', 8 * 60, 7 * 60, 0xFFFF9800),
  WorkPeriod.evening: PresetShift('مسائي', 15 * 60, 7 * 60, 0xFF4CAF50),
  WorkPeriod.night: PresetShift('نايت', 22 * 60, 10 * 60, 0xFF3F51B5),
};

/// The longer shifts people work.
const kLongShifts = [
  PresetShift('8ص - 8م', 8 * 60, 12 * 60, 0xFF00897B),
  PresetShift('10ص - 10م', 10 * 60, 12 * 60, 0xFF8E24AA),
  PresetShift('8ص - 10م', 8 * 60, 14 * 60, 0xFFD81B60),
  PresetShift('8م - 8ص', 20 * 60, 12 * 60, 0xFF5D4037),
  PresetShift('8م - 10ص', 20 * 60, 14 * 60, 0xFF455A64),
];

/// The reception's usual numbers (morning, evening, night). The night has
/// one person in emergency and one in operations.
const kReceptionNeeds = [
  PresetNeed(['شباك', 'شباك حجز', 'حجز'], 6, 3, 0),
  PresetNeed(['موافقات'], 2, 1, 0),
  PresetNeed(['سويتش'], 1, 1, 0),
  PresetNeed(['طوارئ'], 1, 1, 1),
  PresetNeed(['عمليات'], 1, 1, 1),
  PresetNeed(['مراجعه'], 1, 0, 0),
  PresetNeed(['صيدليه'], 1, 0, 0),
];

/// Loose comparison of place names: ignores "ال", ة/ه, أ/إ/آ and spaces.
String normalizeAreaName(String s) {
  var n = s.trim().replaceAll(RegExp(r'\s+'), ' ');
  n = n
      .replaceAll('ة', 'ه')
      .replaceAll(RegExp('[أإآ]'), 'ا')
      .replaceAll('ى', 'ي');
  n = n
      .split(' ')
      .map((w) => w.startsWith('ال') && w.length > 3 ? w.substring(2) : w)
      .join(' ');
  return n.toLowerCase();
}

/// What applying the preset would do.
class ReceptionPlan {
  /// Shifts that do not exist yet.
  final List<PresetShift> shiftsToCreate;

  /// Existing plain shift per part of the day (null = will be created).
  final Map<WorkPeriod, ShiftTemplateEntity?> periodTemplates;

  /// Places found, with their numbers.
  final List<(ReceptionArea, PresetNeed)> places;

  /// Preset places with no matching place in the app.
  final List<String> missingPlaces;

  const ReceptionPlan({
    required this.shiftsToCreate,
    required this.periodTemplates,
    required this.places,
    required this.missingPlaces,
  });
}

ReceptionPlan planReception(
    List<ReceptionArea> areas, List<ShiftTemplateEntity> templates) {
  final live = templates.where((t) => t.isActive).toList();
  ShiftTemplateEntity? find(PresetShift s) => live.where(s.matches).firstOrNull;

  final periodTemplates = {
    for (final e in kPeriodShifts.entries) e.key: find(e.value),
  };
  final toCreate = [
    for (final e in kPeriodShifts.entries)
      if (periodTemplates[e.key] == null) e.value,
    for (final s in kLongShifts)
      if (find(s) == null) s,
  ];

  final active = areas.where((a) => a.isActive).toList();
  final places = <(ReceptionArea, PresetNeed)>[];
  final missing = <String>[];
  for (final need in kReceptionNeeds) {
    final wanted = need.names.map(normalizeAreaName).toSet();
    final area = active
        .where((a) => wanted.contains(normalizeAreaName(a.name)))
        .firstOrNull;
    if (area == null) {
      missing.add(need.names.first);
    } else {
      places.add((area, need));
    }
  }
  return ReceptionPlan(
    shiftsToCreate: toCreate,
    periodTemplates: periodTemplates,
    places: places,
    missingPlaces: missing,
  );
}

/// Whether [t] is the plain shift of a part of the day.
bool isPeriodShift(ShiftTemplateEntity t) =>
    kPeriodShifts.values.any((s) => s.matches(t));
