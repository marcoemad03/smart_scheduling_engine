// Enums
enum UserRole { admin, supervisor, employee }

enum ScheduleStatus { draft, published, archived }

enum ConflictSeverity { warning, error }

enum ConflictType {
  employeeTimeOverlap,
  areaTimeOverlap,
  maxHoursExceeded,
  availabilityConflict,
  leaveConflict,
  inactiveArea,
  notQualifiedArea,
  staffingNotSatisfied,
  consecutiveDaysExceeded,

  /// Placed on one of the person's weekly days off (allowed; reported).
  workingOnDayOff,
}
