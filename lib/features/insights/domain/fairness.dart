import 'dart:math' as math;

import 'package:reception_workforce_scheduler/features/employees/domain/entities/employee.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/entities/schedule_entities.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/services/coverage_calculator.dart';
import 'package:reception_workforce_scheduler/features/staffing/domain/entities/staffing_requirement.dart';

class PersonLoad {
  final String employeeId;
  final String name;
  final double hours;
  final int shifts;
  final int nights;
  final int weekends;
  final double overtimeHours;

  const PersonLoad({
    required this.employeeId,
    required this.name,
    required this.hours,
    required this.shifts,
    required this.nights,
    required this.weekends,
    required this.overtimeHours,
  });
}

bool isNightWork(ScheduleAssignment a) =>
    a.isOvernight || a.startDateTime.hour >= 21;

/// Totals per active employee over [assignments], which cover whole weeks.
/// Overtime is counted week by week against each person's own limit.
/// Weeks are 7-day blocks starting at [firstWeekStart].
List<PersonLoad> computeLoads({
  required List<ScheduleAssignment> assignments,
  required List<Employee> employees,
  required Set<int> weekendDays,
  required DateTime firstWeekStart,
}) {
  final origin = DateTime.utc(
      firstWeekStart.year, firstWeekStart.month, firstWeekStart.day);
  int weekOf(DateTime d) =>
      DateTime.utc(d.year, d.month, d.day).difference(origin).inDays ~/ 7;

  final out = <PersonLoad>[];
  for (final e in employees.where((e) => e.isActive)) {
    final mine = assignments.where((a) => a.employeeId == e.id).toList();
    final perWeek = <int, double>{};
    for (final a in mine) {
      final w = weekOf(a.startDateTime);
      perWeek[w] = (perWeek[w] ?? 0) + a.duration.inMinutes / 60;
    }
    out.add(PersonLoad(
      employeeId: e.id,
      name: e.fullName,
      hours: perWeek.values.fold(0, (s, h) => s + h),
      shifts: mine.length,
      nights: mine.where(isNightWork).length,
      weekends: mine
          .where((a) => weekendDays.contains(a.startDateTime.weekday))
          .length,
      overtimeHours: perWeek.values
          .fold(0, (s, h) => s + math.max(0, h - e.maxWeeklyHours)),
    ));
  }
  out.sort((a, b) => b.hours.compareTo(a.hours));
  return out;
}

/// 100 = everyone carries the same amount; lower = more uneven. Based on the
/// coefficient of variation. Null when there is nothing to compare.
int? fairnessScore(Iterable<num> values) {
  final v = values.toList();
  if (v.length < 2) return null;
  final mean = v.fold<double>(0, (s, x) => s + x) / v.length;
  if (mean == 0) return null;
  final variance =
      v.fold<double>(0, (s, x) => s + math.pow(x - mean, 2)) / v.length;
  return (100 * (1 - math.sqrt(variance) / mean)).clamp(0, 100).round();
}

/// Makes free text safe for one spreadsheet cell.
String _cell(String s) {
  // A leading = + - @ would be run as a formula by the spreadsheet.
  final t = s.replaceAll(RegExp(r'[\t\r\n]'), ' ');
  return RegExp(r'^[=+\-@]').hasMatch(t) ? "'$t" : t;
}

/// Share of required posts that were filled, per week (null = nothing
/// required). Surplus in one slot never hides a gap in another.
List<({DateTime weekStart, int? percent})> weeklyCoverage({
  required List<ScheduleAssignment> assignments,
  required List<ResolvedRequirement> requirements,
  required DateTime firstWeekStart,
  required int weeks,
}) {
  const calculator = CoverageCalculator();
  return [
    for (var i = 0; i < weeks; i++)
      () {
        final start = DateTime(firstWeekStart.year, firstWeekStart.month,
            firstWeekStart.day + 7 * i);
        final week = calculator.calculateForWeek(
            weekStart: start,
            assignments: assignments,
            requirements: requirements);
        final need = week.totalRequired;
        return (
          weekStart: start,
          percent: need == 0
              ? null
              : (100 * (need - week.totalMissing) / need).floor(),
        );
      }(),
  ];
}

/// One row per shift, oldest first, for pasting into a spreadsheet.
String shiftsToTsv({
  required List<ScheduleAssignment> assignments,
  required Map<String, String> employeeNames,
  required Map<String, String> areaNames,
  required List<String> header,
}) {
  String two(int n) => n.toString().padLeft(2, '0');
  String time(DateTime d) => '${two(d.hour)}:${two(d.minute)}';
  final sorted = [...assignments]
    ..sort((a, b) => a.startDateTime.compareTo(b.startDateTime));
  return [
    header.join('\t'),
    for (final a in sorted)
      [
        '${a.startDateTime.year}-${two(a.startDateTime.month)}-${two(a.startDateTime.day)}',
        time(a.startDateTime),
        time(a.endDateTime),
        _cell(areaNames[a.areaId] ?? a.areaId),
        _cell(employeeNames[a.employeeId] ?? a.employeeId),
      ].join('\t'),
  ].join('\n');
}

/// Tab-separated text that pastes straight into Excel or Google Sheets.
String loadsToTsv(List<PersonLoad> loads, List<String> header) {
  return [
    header.join('\t'),
    for (final p in loads)
      [
        _cell(p.name),
        p.hours.toStringAsFixed(1),
        '${p.shifts}',
        '${p.nights}',
        '${p.weekends}',
        p.overtimeHours.toStringAsFixed(1),
      ].join('\t'),
  ].join('\n');
}
