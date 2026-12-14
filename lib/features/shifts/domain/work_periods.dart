import 'dart:math';

/// The three parts of the reception day. Staffing numbers are set per part,
/// and an employee can have a fixed place in each part.
enum WorkPeriod { morning, evening, night }

/// Hours a normal working day has when the settings say nothing; time beyond
/// the settings' `baseDailyHours` is extra.
const kBaseDailyHours = 8;

extension WorkPeriodWindow on WorkPeriod {
  /// Minutes from midnight where the part starts.
  int get startMinute => switch (this) {
        WorkPeriod.morning => 8 * 60,
        WorkPeriod.evening => 15 * 60,
        WorkPeriod.night => 22 * 60,
      };

  /// Minutes from midnight where the part ends; the night ends at 08:00 the
  /// next day (beyond 1440).
  int get endMinute => switch (this) {
        WorkPeriod.morning => 15 * 60,
        WorkPeriod.evening => 22 * 60,
        WorkPeriod.night => 32 * 60,
      };
}

/// One stretch of a shift that falls inside a single part of the day.
/// Minutes are counted from midnight of the shift's day and may pass 1440.
class PeriodPiece {
  final int startMinute;
  final int endMinute;
  final WorkPeriod period;
  const PeriodPiece(this.startMinute, this.endMinute, this.period);

  int get minutes => endMinute - startMinute;
}

/// Cuts a shift that starts at [startMinute] and lasts [durationMinutes] at
/// every boundary between the parts of the day.
List<PeriodPiece> splitByPeriod(int startMinute, int durationMinutes) {
  final end = startMinute + durationMinutes;
  final pieces = <PeriodPiece>[];
  // Look at the parts of the previous, same and next days so shifts that
  // start before 08:00 or run past midnight are cut correctly.
  for (final offset in const [-1440, 0, 1440]) {
    for (final p in WorkPeriod.values) {
      final s = max(startMinute, p.startMinute + offset);
      final e = min(end, p.endMinute + offset);
      if (e > s) pieces.add(PeriodPiece(s, e, p));
    }
  }
  pieces.sort((a, b) => a.startMinute.compareTo(b.startMinute));
  return pieces;
}

/// The part of the day a shift mostly belongs to.
WorkPeriod mainPeriodOf(int startMinute, int durationMinutes) {
  final byPeriod = <WorkPeriod, int>{};
  for (final p in splitByPeriod(startMinute, durationMinutes)) {
    byPeriod[p.period] = (byPeriod[p.period] ?? 0) + p.minutes;
  }
  if (byPeriod.isEmpty) return WorkPeriod.morning;
  return byPeriod.entries.reduce((a, b) => b.value > a.value ? b : a).key;
}

/// Whether a stretch of work counts toward a staffing window: it must cover
/// more than half of the window.
bool countsForWindow(int overlapMinutes, int windowMinutes) =>
    windowMinutes > 0 && overlapMinutes * 2 > windowMinutes;
