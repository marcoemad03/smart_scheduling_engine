import 'package:reception_workforce_scheduler/features/schedules/domain/services/coverage_calculator.dart';

/// A stretch of one day where an area has fewer people than required.
class ScheduleGap {
  final DateTime date;
  final String areaId;
  final int startMinute;
  final int endMinute;
  final int missing;

  const ScheduleGap({
    required this.date,
    required this.areaId,
    required this.startMinute,
    required this.endMinute,
    required this.missing,
  });

  DateTime get start => DateTime(date.year, date.month, date.day)
      .add(Duration(minutes: startMinute));
  DateTime get end => DateTime(date.year, date.month, date.day)
      .add(Duration(minutes: endMinute));
}

/// Lists every understaffed interval of the week, in calendar order.
///
/// Reads the coverage engine's result, so it always agrees with the numbers
/// the rest of the app shows.
List<ScheduleGap> findGaps(WeekCoverageResult coverage) {
  final gaps = <ScheduleGap>[];
  for (final day in coverage.days) {
    for (final i in day.intervals) {
      if (i.missingCount <= 0) continue;
      gaps.add(ScheduleGap(
        date: day.date,
        areaId: i.areaId,
        startMinute: i.startMinute,
        endMinute: i.endMinute,
        missing: i.missingCount,
      ));
    }
  }
  gaps.sort((a, b) {
    final d = a.date.compareTo(b.date);
    return d != 0 ? d : a.startMinute.compareTo(b.startMinute);
  });
  return gaps;
}
