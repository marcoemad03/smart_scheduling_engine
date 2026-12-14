import 'package:reception_workforce_scheduler/core/utils/date_time_utils.dart';
import 'package:reception_workforce_scheduler/features/availability/domain/entities/availability_block.dart';
import 'package:reception_workforce_scheduler/features/employees/domain/entities/employee.dart';
import 'package:reception_workforce_scheduler/features/leaves/domain/entities/leave_request.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/entities/schedule_entities.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/services/schedule_generator.dart';
import 'package:reception_workforce_scheduler/features/settings/domain/entities/system_settings.dart';

/// Shifts of [employeeId] that overlap the period [from]..[to].
List<ScheduleAssignment> shiftsOverlapping(
  Iterable<ScheduleAssignment> all,
  String employeeId,
  DateTime from,
  DateTime to,
) =>
    all
        .where((a) =>
            a.employeeId == employeeId &&
            a.startDateTime.isBefore(to) &&
            from.isBefore(a.endDateTime))
        .toList()
      ..sort((a, b) => a.startDateTime.compareTo(b.startDateTime));

/// Colleagues who can take [shift] without breaking any rule (overlap, hours,
/// rest, area, leave, availability), best first. The shift's current owner
/// and anyone in [exclude] are left out.
List<GapCandidate> colleaguesFor({
  required ScheduleAssignment shift,
  required List<Employee> employees,
  required List<ScheduleAssignment> week,
  required SystemSettings settings,
  List<AvailabilityBlock> availabilities = const [],
  List<LeaveRequest> leaves = const [],
  Set<String> exclude = const {},
  int limit = 50,
}) {
  final pool = employees
      .where((e) =>
          e.isActive && e.id != shift.employeeId && !exclude.contains(e.id))
      .toList();
  final planner = ScheduleGenerator(
    settings: settings,
    employees: pool,
    areas: const [],
    requirements: const [],
    availabilities: availabilities,
    leaves: leaves,
    weekStart: DateTimeUtils.getStartOfWeek(shift.startDateTime),
    createdBy: '',
  );
  final working = week.where((a) => a.id != shift.id).toList();
  return planner.rankCandidates(
      shift.areaId, shift.startDateTime, shift.endDateTime, working,
      limit: limit);
}

/// Why [employee] cannot take [shift], or null when they can.
AssignBlocker? blockerFor({
  required Employee employee,
  required ScheduleAssignment shift,
  required List<ScheduleAssignment> week,
  required SystemSettings settings,
  List<AvailabilityBlock> availabilities = const [],
  List<LeaveRequest> leaves = const [],
}) {
  final planner = ScheduleGenerator(
    settings: settings,
    employees: [employee],
    areas: const [],
    requirements: const [],
    availabilities: availabilities,
    leaves: leaves,
    weekStart: DateTimeUtils.getStartOfWeek(shift.startDateTime),
    createdBy: '',
  );
  return planner.blockerForWindow(
      employee,
      shift.startDateTime,
      shift.endDateTime,
      shift.areaId,
      week.where((a) => a.id != shift.id).toList());
}
