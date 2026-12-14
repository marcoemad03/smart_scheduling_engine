import 'package:intl/intl.dart';
import 'package:reception_workforce_scheduler/core/constants/enums.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/services/conflict_detector.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';

/// The alert worded in the app's language, from the values the detector
/// recorded. Falls back to the English text when a value is missing.
String conflictText(AppLocalizations l10n, ScheduleConflict c) {
  final a = c.args;
  String day() {
    final d = a['date'];
    return d is DateTime
        ? DateFormat('EEEE d MMM', l10n.localeName).format(d)
        : '';
  }

  String hours(String key) {
    final v = a[key];
    if (v is! num) return '';
    final text = v.toStringAsFixed(1);
    return text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
  }

  String text(String key) => a[key]?.toString() ?? '';
  int count(String key) => (a[key] as num?)?.toInt() ?? 0;

  final needsValues = c.type != ConflictType.availabilityConflict &&
      c.type != ConflictType.leaveConflict;
  if (needsValues && a.isEmpty) return c.message;
  return switch (c.type) {
    ConflictType.employeeTimeOverlap => l10n.cfOverlap(day()),
    ConflictType.maxHoursExceeded => a['over'] == true
        ? l10n.cfOvertime(hours('hours'), hours('limit'))
        : l10n.cfOverHours(hours('hours'), hours('limit')),
    ConflictType.availabilityConflict => l10n.cfUnavailable,
    ConflictType.leaveConflict => l10n.cfOnLeave,
    ConflictType.consecutiveDaysExceeded =>
      l10n.cfStreak(count('days'), count('limit')),
    ConflictType.inactiveArea => l10n.cfInactiveArea(text('area')),
    ConflictType.notQualifiedArea => l10n.cfNotAllowed(text('area')),
    ConflictType.staffingNotSatisfied =>
      l10n.cfShortage(text('area'), day(), count('have'), count('need')),
    ConflictType.areaTimeOverlap => c.message,
    ConflictType.workingOnDayOff => l10n.cfDayOff(day()),
    ConflictType.dailyHoursExceeded =>
      l10n.cfTooLong(hours('hours'), hours('limit')),
    ConflictType.restTooShort =>
      l10n.cfShortRest(hours('hours'), hours('limit')),
  };
}
