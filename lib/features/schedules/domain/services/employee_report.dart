import 'package:reception_workforce_scheduler/features/employees/domain/entities/employee.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/entities/schedule_entities.dart';

/// One employee's week at a glance: the data behind the per-person report
/// and the WhatsApp message.
class EmployeeWeekReport {
  final Employee employee;

  /// Shifts in chronological order.
  final List<ScheduleAssignment> shifts;
  final double totalHours;
  final int daysWorked;
  final int nightShifts;
  final int weekendShifts;

  /// Days of the week with no shift.
  final List<DateTime> offDays;

  const EmployeeWeekReport({
    required this.employee,
    required this.shifts,
    required this.totalHours,
    required this.daysWorked,
    required this.nightShifts,
    required this.weekendShifts,
    required this.offDays,
  });

  bool get hasShifts => shifts.isNotEmpty;

  /// Stable fingerprint of this person's shifts (who/where/when). Two equal
  /// fingerprints mean nothing changed for them, so no new message is needed.
  String get fingerprint => shifts
      .map((a) =>
          '${a.areaId}|${a.startDateTime.millisecondsSinceEpoch}|${a.endDateTime.millisecondsSinceEpoch}')
      .join(';');
}

bool _isNight(ScheduleAssignment a) =>
    a.isOvernight || a.startDateTime.hour >= 21;

/// Builds one report per active employee for the week starting [weekStart].
/// People without shifts are kept (with [EmployeeWeekReport.hasShifts] false)
/// so the manager sees who is off the whole week.
List<EmployeeWeekReport> buildEmployeeReports({
  required DateTime weekStart,
  required List<ScheduleAssignment> assignments,
  required List<Employee> employees,
}) {
  final start = DateTime(weekStart.year, weekStart.month, weekStart.day);
  final days = List.generate(7, (i) => start.add(Duration(days: i)));

  final reports = <EmployeeWeekReport>[];
  for (final e in employees.where((e) => e.isActive)) {
    final mine = assignments.where((a) => a.employeeId == e.id).toList()
      ..sort((a, b) => a.startDateTime.compareTo(b.startDateTime));
    final worked = <DateTime>{
      for (final a in mine)
        DateTime(
            a.scheduledDate.year, a.scheduledDate.month, a.scheduledDate.day)
    };
    reports.add(EmployeeWeekReport(
      employee: e,
      shifts: mine,
      totalHours: mine.fold(0.0, (s, a) => s + a.duration.inMinutes / 60.0),
      daysWorked: worked.length,
      nightShifts: mine.where(_isNight).length,
      weekendShifts: mine.where((a) => a.startDateTime.weekday >= 6).length,
      offDays: days.where((d) => !worked.contains(d)).toList(),
    ));
  }
  reports.sort((a, b) => a.employee.fullName
      .toLowerCase()
      .compareTo(b.employee.fullName.toLowerCase()));
  return reports;
}
