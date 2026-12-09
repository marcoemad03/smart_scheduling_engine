import 'package:reception_workforce_scheduler/core/utils/text_utils.dart';

/// A ready-made hospital setup the manager can adopt with one tap and then
/// adjust: typical areas, three 8-hour shifts and a sensible headcount.
class PackArea {
  final String key;
  final String nameEn;
  final String nameAr;
  final String icon;
  const PackArea(this.key, this.nameEn, this.nameAr, this.icon);

  String name(bool arabic) => arabic ? nameAr : nameEn;
}

class PackShift {
  final String key;
  final String nameEn;
  final String nameAr;
  final int startMinute;
  final int durationMinutes;
  final int colorValue;
  const PackShift(this.key, this.nameEn, this.nameAr, this.startMinute,
      this.durationMinutes, this.colorValue);

  String name(bool arabic) => arabic ? nameAr : nameEn;
  bool get isNight =>
      startMinute + durationMinutes > 1440 || startMinute >= 1260;
}

const hospitalAreas = <PackArea>[
  PackArea('emergency', 'Emergency', 'الطوارئ', 'emergency'),
  PackArea('clinics', 'Outpatient clinics', 'العيادات الخارجية', 'clinics'),
  PackArea('pharmacy', 'Pharmacy', 'الصيدلية', 'pharmacy'),
  PackArea('reception', 'Main reception', 'الاستقبال الرئيسي', 'reception'),
];

const hospitalShifts = <PackShift>[
  PackShift('morning', 'Morning', 'صباحي', 7 * 60, 480, 0xFF1E6FD9),
  PackShift('evening', 'Evening', 'مسائي', 15 * 60, 480, 0xFFC77700),
  PackShift('night', 'Night', 'ليلي', 23 * 60, 480, 0xFF546E7A),
];

/// Headcount per area and shift, every day of the week.
const _headcount = <String, Map<String, int>>{
  'emergency': {'morning': 2, 'evening': 2, 'night': 1},
  'clinics': {'morning': 3, 'evening': 1},
  'pharmacy': {'morning': 1, 'evening': 1},
  'reception': {'morning': 2, 'evening': 1, 'night': 1},
};

String? _areaKey(String name) {
  final n = normalizeName(name);
  for (final a in hospitalAreas) {
    if (normalizeName(a.nameEn) == n || normalizeName(a.nameAr) == n) {
      return a.key;
    }
  }
  return null;
}

String? _shiftKey(String name) {
  final n = normalizeName(name);
  for (final s in hospitalShifts) {
    if (normalizeName(s.nameEn) == n || normalizeName(s.nameAr) == n) {
      return s.key;
    }
  }
  return null;
}

/// Suggested headcount for an area/shift pair by name (works for the pack's
/// English and Arabic names); 0 when the pair is not part of the pack.
int packHeadcountFor(String areaName, String shiftName) {
  final a = _areaKey(areaName);
  final s = _shiftKey(shiftName);
  if (a == null || s == null) return 0;
  return _headcount[a]?[s] ?? 0;
}
