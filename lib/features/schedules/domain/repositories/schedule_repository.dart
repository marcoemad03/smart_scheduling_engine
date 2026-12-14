import 'package:reception_workforce_scheduler/features/schedules/domain/entities/schedule_entities.dart';

abstract class ScheduleRepository {
  Future<WeeklySchedule?> getScheduleByWeek(DateTime weekStart);
  Future<List<WeeklySchedule>> getAllSchedules();

  /// The latest saved week and its pending (unpublished) edits, read from the
  /// server, bypassing caches. Used to recover from a save conflict.
  Future<({WeeklySchedule? week, WeeklySchedule? pending})> getLatest(
      DateTime weekStart);

  /// Saves the week and returns the server-side `updatedAt` of the stored
  /// document, which the caller must keep for optimistic concurrency checks.
  Future<DateTime?> saveSchedule(WeeklySchedule schedule);

  /// Stores a snapshot of [schedule] in the week's version history.
  Future<void> archiveScheduleVersion(WeeklySchedule schedule);
  Future<void> deleteSchedule(String scheduleId);
  Future<List<WeeklySchedule>> getScheduleTemplates();
  Future<void> saveScheduleTemplate(WeeklySchedule template, String name);

  /// Employees may only ever read PUBLISHED schedules through this method.
  Future<WeeklySchedule?> getPublishedScheduleByWeek(DateTime weekStart);

  /// Live updates of the published schedule for a week.
  Stream<WeeklySchedule?> watchPublishedScheduleByWeek(DateTime weekStart);

  /// Unpublished edits to a week that is already published. They are kept
  /// apart so employees keep seeing the published week until the admin
  /// presses "publish changes". Managers only.
  Future<WeeklySchedule?> getPendingEdits(DateTime weekStart);
  Future<void> savePendingEdits(WeeklySchedule schedule);
  Future<void> discardPendingEdits(DateTime weekStart);
}
