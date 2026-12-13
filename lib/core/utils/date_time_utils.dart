class DateTimeUtils {
  /// The work week runs Saturday to Friday (Friday is the usual day off).
  static const int firstDayOfWeek = DateTime.saturday;

  /// Saturday on or before [date], at midnight.
  static DateTime getStartOfWeek(DateTime date) {
    final diff = (date.weekday - firstDayOfWeek) % 7;
    return DateTime(date.year, date.month, date.day - diff);
  }

  /// Friday of [date]'s week, at 23:59:59.
  static DateTime getEndOfWeek(DateTime date) {
    final start = getStartOfWeek(date);
    return DateTime(start.year, start.month, start.day + 6, 23, 59, 59);
  }

  /// Days after the week's Saturday (Saturday 0 ... Friday 6).
  static int dayIndex(int weekday) => (weekday - firstDayOfWeek) % 7;

  // Check if datetime is between two dates
  static bool isBetween(DateTime date, DateTime start, DateTime end) {
    return date.isAtSameMomentAs(start) ||
        date.isAfter(start) && date.isBefore(end);
  }

  // Format time without date
  static String formatTime(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  // Generate unique ID
  static String generateId() {
    return DateTime.now().millisecondsSinceEpoch.toString();
  }

  /// Weekdays (Mon=1 ... Sun=7) in the week's order: Saturday first.
  static List<int> daysOfWeek() => [6, 7, 1, 2, 3, 4, 5];

  static List<String> dayNames() =>
      ['Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri'];

  // Get day name
  static String getDayName(int weekday) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[weekday - 1];
  }

  // Minutes in a day
  static int minutesInDay = 1440;

  // Convert hour/minute to minutes from midnight
  static int toMinutes(int hour, int minute) => hour * 60 + minute;

  // Convert minutes to hour/minute
  static Map<String, int> fromMinutes(int totalMinutes) {
    final hours = totalMinutes ~/ 60;
    final mins = totalMinutes % 60;
    return {'hours': hours, 'minutes': mins};
  }
}
