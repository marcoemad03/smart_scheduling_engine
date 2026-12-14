import 'package:reception_workforce_scheduler/features/schedules/domain/entities/schedule_entities.dart';
import 'package:reception_workforce_scheduler/features/settings/domain/entities/system_settings.dart';

enum WorkRuleKind {
  /// One continuous stretch of work (back-to-back shifts count as one) is
  /// longer than the daily limit, e.g. 07–15 followed by 15–23.
  tooLong,

  /// Too little rest between two shifts, e.g. 15–23 followed by 07–15.
  shortRest,
}

class WorkRuleIssue {
  final WorkRuleKind kind;

  /// Stretch length ([WorkRuleKind.tooLong]) or rest ([WorkRuleKind.shortRest]).
  final double hours;
  final double limit;

  const WorkRuleIssue(this.kind, this.hours, this.limit);
}

/// Back-to-back shifts form one stretch only when the other shift is a real
/// shift (it has a template); the pieces of one split shift do not.
///
/// Checks the daily-length and rest rules for a shift from [start] to [end]
/// against the same person's [others] (their other shifts; the shift itself
/// must not be in the list). Returns null when both rules hold, or when the
/// settings allow double shifts.
WorkRuleIssue? checkWorkRules({
  required DateTime start,
  required DateTime end,
  required Iterable<ScheduleAssignment> others,
  required SystemSettings settings,
}) {
  if (settings.allowDoubleShifts) return null;
  final mine = others.toList();

  if (settings.maxDailyHours > 0) {
    // Grow the stretch with every shift that touches it.
    var s = start;
    var e = end;
    var grew = true;
    var combined = false;
    while (grew) {
      grew = false;
      for (final o in mine) {
        // Pieces of one long shift cut where the fixed place changes carry
        // no template: together they are still one shift, not a double.
        if (o.shiftTemplateId == null) continue;
        final touches =
            !o.startDateTime.isAfter(e) && !o.endDateTime.isBefore(s);
        if (!touches) continue;
        combined = true;
        if (o.startDateTime.isBefore(s)) {
          s = o.startDateTime;
          grew = true;
        }
        if (o.endDateTime.isAfter(e)) {
          e = o.endDateTime;
          grew = true;
        }
      }
    }
    final hours = e.difference(s).inMinutes / 60.0;
    // One long shift on its own is the manager's choice (its template);
    // only two shifts joined into one stretch count as a double.
    if (combined && hours > settings.maxDailyHours + 0.01) {
      return WorkRuleIssue(WorkRuleKind.tooLong, hours, settings.maxDailyHours);
    }
  }

  if (settings.minRestHours > 0) {
    for (final o in mine) {
      Duration? gap;
      if (!o.endDateTime.isAfter(start)) gap = start.difference(o.endDateTime);
      if (!o.startDateTime.isBefore(end)) gap = o.startDateTime.difference(end);
      if (gap == null || gap == Duration.zero) continue;
      final hours = gap.inMinutes / 60.0;
      if (hours < settings.minRestHours - 0.01) {
        return WorkRuleIssue(
            WorkRuleKind.shortRest, hours, settings.minRestHours);
      }
    }
  }
  return null;
}
