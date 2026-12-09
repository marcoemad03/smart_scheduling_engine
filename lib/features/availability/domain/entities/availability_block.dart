class AvailabilityBlock {
  final String availabilityId;
  final String employeeId;
  final DateTime startDateTime;
  final DateTime endDateTime;
  final bool isAvailable;
  final bool isRecurring;
  final List<int> recurrenceDays;
  final DateTime createdAt;

  AvailabilityBlock({
    required this.availabilityId,
    required this.employeeId,
    required this.startDateTime,
    required this.endDateTime,
    required this.isAvailable,
    required this.isRecurring,
    required this.recurrenceDays,
    required this.createdAt,
  });

  /// Whether this block intersects the window [start, end).
  ///
  /// One-off blocks compare absolute times. Recurring blocks repeat on
  /// [recurrenceDays] (ISO weekdays, empty = the weekday of [startDateTime])
  /// using only their time-of-day; a block whose end time-of-day is not after
  /// its start wraps past midnight. The day before [start] is checked too so a
  /// wrapping block from the previous evening is not missed.
  bool overlaps(DateTime start, DateTime end) {
    if (!isRecurring) {
      return start.isBefore(endDateTime) && startDateTime.isBefore(end);
    }
    final days =
        recurrenceDays.isEmpty ? [startDateTime.weekday] : recurrenceDays;
    var day = DateTime(start.year, start.month, start.day - 1);
    final last = DateTime(end.year, end.month, end.day);
    while (!day.isAfter(last)) {
      if (days.contains(day.weekday)) {
        final blockStart = DateTime(day.year, day.month, day.day,
            startDateTime.hour, startDateTime.minute);
        var blockEnd = DateTime(
            day.year, day.month, day.day, endDateTime.hour, endDateTime.minute);
        if (!blockEnd.isAfter(blockStart)) {
          blockEnd = blockEnd.add(const Duration(days: 1));
        }
        if (start.isBefore(blockEnd) && blockStart.isBefore(end)) return true;
      }
      day = DateTime(day.year, day.month, day.day + 1);
    }
    return false;
  }
}

