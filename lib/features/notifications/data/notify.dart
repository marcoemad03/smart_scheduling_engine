import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/entities/schedule_entities.dart';

/// In-app notifications written by the manager's actions. Every function is
/// best-effort: a failure here never undoes or blocks the action itself.
///
/// Notifications store a `type` plus data; the employee's app turns them into
/// text in the employee's own language.

/// One notification per employee per week (`week_{scheduleId}_{employeeId}`).
/// Publishing again only notifies people whose shifts actually changed, and
/// tells people whose shifts were all removed.
Future<void> notifySchedulePublished(
    FirebaseFirestore db, WeeklySchedule schedule) async {
  try {
    final byEmployee = <String, List<ScheduleAssignment>>{};
    for (final a in schedule.assignments) {
      byEmployee.putIfAbsent(a.employeeId, () => []).add(a);
    }
    final col = db.collection('notifications');
    final earlier = await col.where('weekId', isEqualTo: schedule.id).get();
    final previous = {
      for (final d in earlier.docs)
        d.data()['userId'] as String? ?? '': d.data()
    };

    final batch = db.batch();
    var writes = 0;
    final everyone = {...byEmployee.keys, ...previous.keys}..remove('');
    for (final employeeId in everyone) {
      final mine = byEmployee[employeeId] ?? const <ScheduleAssignment>[];
      final signature = _signature(mine);
      final before = previous[employeeId];
      if (before == null && mine.isEmpty) continue;
      if (before != null && before['signature'] == signature) continue;
      batch.set(col.doc('week_${schedule.id}_$employeeId'), {
        'userId': employeeId,
        'title': '',
        'body': '',
        'type': before == null ? 'schedule_published' : 'schedule_changed',
        'isRead': false,
        'createdAt': Timestamp.now(),
        'weekId': schedule.id,
        'weekStart': Timestamp.fromDate(schedule.weekStartDate),
        'shifts': mine.length,
        'signature': signature,
      });
      writes++;
    }
    if (writes > 0) await batch.commit();
  } catch (_) {
    // Notifications are a courtesy; the schedule is already published.
  }
}

String _signature(List<ScheduleAssignment> shifts) {
  final parts = [
    for (final a in shifts)
      '${a.startDateTime.millisecondsSinceEpoch}-${a.endDateTime.millisecondsSinceEpoch}-${a.areaId}'
  ]..sort();
  return parts.join(',');
}

/// Tells the employee that a leave request was decided.
void notifyLeaveDecision(
    FirebaseFirestore db, String requestId, bool approved) {
  unawaited(() async {
    try {
      final d =
          (await db.collection('leaveRequests').doc(requestId).get()).data();
      final employeeId = d?['employeeId'] as String? ?? '';
      if (employeeId.isEmpty) return;
      await db.collection('notifications').add({
        'userId': employeeId,
        'title': '',
        'body': '',
        'type': approved ? 'leave_approved' : 'leave_rejected',
        'isRead': false,
        'createdAt': Timestamp.now(),
        if (d?['startDateTime'] is Timestamp) 'from': d!['startDateTime'],
        if (d?['endDateTime'] is Timestamp) 'to': d!['endDateTime'],
      });
    } catch (_) {}
  }());
}

/// Tells the requester (and the colleague taking over, if any) that a swap
/// request was decided.
void notifySwapDecision(FirebaseFirestore db, String swapId, bool approved) {
  unawaited(() async {
    try {
      final d = (await db.collection('swapRequests').doc(swapId).get()).data();
      if (d == null) return;
      final requester = d['requestingEmployeeId'] as String? ?? '';
      final taker = approved ? d['targetEmployeeId'] as String? ?? '' : '';
      final batch = db.batch();
      if (requester.isNotEmpty) {
        batch.set(db.collection('notifications').doc(), {
          'userId': requester,
          'title': '',
          'body': '',
          'type': approved ? 'swap_approved' : 'swap_rejected',
          'isRead': false,
          'createdAt': Timestamp.now(),
          if (d['preferredDatetime'] is Timestamp)
            'from': d['preferredDatetime'],
        });
      }
      // The colleague taking over learns about their new shift.
      if (taker.isNotEmpty && taker != requester) {
        batch.set(db.collection('notifications').doc(),
            _shiftAssigned(taker, d['preferredDatetime']));
      }
      if (requester.isNotEmpty || taker.isNotEmpty) await batch.commit();
    } catch (_) {}
  }());
}

Map<String, dynamic> _shiftAssigned(String employeeId, Object? start) => {
      'userId': employeeId,
      'title': '',
      'body': '',
      'type': 'shift_assigned',
      'isRead': false,
      'createdAt': Timestamp.now(),
      if (start is Timestamp) 'from': start,
    };

/// Tells colleagues that they took over shifts (for example from someone on
/// leave): one notification per shift.
void notifyShiftsAssigned(
    FirebaseFirestore db, List<(String employeeId, DateTime start)> shifts) {
  if (shifts.isEmpty) return;
  unawaited(() async {
    try {
      final batch = db.batch();
      for (final (employeeId, start) in shifts) {
        batch.set(db.collection('notifications').doc(),
            _shiftAssigned(employeeId, Timestamp.fromDate(start)));
      }
      await batch.commit();
    } catch (_) {}
  }());
}
