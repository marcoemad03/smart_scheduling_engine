import 'package:reception_workforce_scheduler/core/session_providers.dart'
    show authEpochProvider;
import 'package:reception_workforce_scheduler/core/live_reads.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reception_workforce_scheduler/core/providers.dart';
import 'package:reception_workforce_scheduler/core/utils/date_time_utils.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/entities/schedule_entities.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/providers/scheduler_providers.dart';

/// The signed-in employee's `Employee.id` (see core/session_providers.dart).
export 'package:reception_workforce_scheduler/core/session_providers.dart'
    show currentEmployeeIdProvider;

class MyWeekData {
  final WeeklySchedule? publishedSchedule;
  final Map<String, String> areaNames;
  final Map<String, String> templateNames;

  const MyWeekData({
    required this.publishedSchedule,
    required this.areaNames,
    this.templateNames = const {},
  });

  /// Only THIS employee's assignments from the PUBLISHED schedule.
  List<ScheduleAssignment> myAssignments(String employeeId) {
    final s = publishedSchedule;
    if (s == null) return [];
    return s.assignments.where((a) => a.employeeId == employeeId).toList();
  }
}

/// Loads the PUBLISHED schedule for a week plus area display names.
/// Live: a publish, a re-publish with changes, or an unpublish reaches the
/// open screen within seconds, with no refresh.
final myWeekProvider = StreamProvider.autoDispose
    .family<MyWeekData, DateTime>((ref, weekStart) async* {
  ref.watch(authEpochProvider);
  final repo = ref.watch(scheduleRepositoryProvider);
  final firestore = ref.watch(firebaseFirestoreProvider);

  final week = DateTimeUtils.getStartOfWeek(weekStart);
  final areasSnapshot =
      await firestore.collection('areas').orderBy('orderIndex').getLive();

  final areaNames = <String, String>{};
  for (final doc in areasSnapshot.docs) {
    final data = doc.data();
    areaNames[data['areaId'] as String? ?? doc.id] =
        data['name'] as String? ?? doc.id;
  }

  final templates = await firestore.collection('shiftTemplates').getLive();
  final templateNames = <String, String>{
    for (final doc in templates.docs)
      doc.data()['templateId'] as String? ?? doc.id:
          doc.data()['name'] as String? ?? '',
  };

  await for (final schedule in repo.watchPublishedScheduleByWeek(week)) {
    yield MyWeekData(
      publishedSchedule: schedule,
      areaNames: areaNames,
      templateNames: templateNames,
    );
  }
});
