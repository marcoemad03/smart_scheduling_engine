import 'package:reception_workforce_scheduler/features/schedules/domain/entities/schedule_entities.dart';

/// Result of re-applying this editor's changes on top of the latest week.
class ScheduleMergeResult {
  final List<ScheduleAssignment> assignments;

  /// Changes of this editor (added, edited or removed shifts) re-applied.
  final int applied;

  /// Shifts both this editor and the other side changed: this editor's
  /// version was kept.
  final int overlapping;

  const ScheduleMergeResult({
    required this.assignments,
    required this.applied,
    required this.overlapping,
  });
}

/// The fields that make two copies of a shift "the same shift". Status and
/// bookkeeping timestamps are left out: publishing changes the status and
/// `copyWith` refreshes `updatedAt`.
String assignmentSignature(ScheduleAssignment a) => [
      a.employeeId,
      a.areaId,
      a.startDateTime.millisecondsSinceEpoch,
      a.endDateTime.millisecondsSinceEpoch,
      a.shiftTemplateId ?? '',
      a.notes ?? '',
    ].join('|');

/// Three-way merge on the assignment id.
///
/// [base] is the week as this editor loaded it, [local] the editor's current
/// version and [remote] the latest saved version. Everything the other side
/// did is kept; on top of it, every shift this editor added, edited or
/// removed is applied again. When both sides changed the same shift, this
/// editor's version wins (the admin is about to review and publish it).
ScheduleMergeResult mergeScheduleEdits({
  required List<ScheduleAssignment> base,
  required List<ScheduleAssignment> local,
  required List<ScheduleAssignment> remote,
}) {
  final baseById = {for (final a in base) a.id: a};
  final localById = {for (final a in local) a.id: a};
  final remoteById = {for (final a in remote) a.id: a};
  final merged = <String, ScheduleAssignment>{
    for (final a in remote) a.id: a,
  };
  var applied = 0;
  var overlapping = 0;

  // Removed here.
  for (final id in baseById.keys) {
    if (localById.containsKey(id)) continue;
    applied++;
    final theirs = remoteById[id];
    if (theirs != null &&
        assignmentSignature(theirs) != assignmentSignature(baseById[id]!)) {
      overlapping++;
    }
    merged.remove(id);
  }

  // Added or edited here.
  for (final a in local) {
    final before = baseById[a.id];
    if (before != null &&
        assignmentSignature(before) == assignmentSignature(a)) {
      continue; // untouched here: keep whatever the other side has
    }
    applied++;
    final theirs = remoteById[a.id];
    if (before != null &&
        (theirs == null ||
            assignmentSignature(theirs) != assignmentSignature(before))) {
      overlapping++;
    }
    merged[a.id] = a;
  }

  return ScheduleMergeResult(
    assignments: merged.values.toList(),
    applied: applied,
    overlapping: overlapping,
  );
}
