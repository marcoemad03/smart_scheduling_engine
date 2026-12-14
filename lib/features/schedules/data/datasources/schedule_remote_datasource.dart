import 'package:reception_workforce_scheduler/core/live_reads.dart';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/weekly_schedule_model.dart';

class ScheduleRemoteDataSource {
  final FirebaseFirestore firestore;

  ScheduleRemoteDataSource({required this.firestore});

  Stream<List<WeeklyScheduleModel>> getAllSchedules() {
    return firestore.collection('weeklySchedules').snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => WeeklyScheduleModel.fromJson(doc.data()))
              .toList(),
        );
  }

  Stream<WeeklyScheduleModel?> getScheduleByWeek(DateTime weekStart) {
    final docId = _docId(weekStart);
    return firestore.collection('weeklySchedules').doc(docId).snapshots().map(
          (doc) =>
              doc.exists ? WeeklyScheduleModel.fromJson(doc.data()!) : null,
        );
  }

  Future<WeeklyScheduleModel?> getScheduleByWeekOnce(DateTime weekStart) async {
    final docId = _docId(weekStart);
    final doc =
        await firestore.collection('weeklySchedules').doc(docId).getLive();
    return doc.exists ? WeeklyScheduleModel.fromJson(doc.data()!) : null;
  }

  Future<List<WeeklyScheduleModel>> getAllSchedulesOnce() async {
    final snapshot = await firestore.collection('weeklySchedules').get();
    return snapshot.docs
        .map((doc) => WeeklyScheduleModel.fromJson(doc.data()))
        .toList();
  }

  Future<DateTime?> saveSchedule(WeeklyScheduleModel schedule) async {
    final docId = _docId(schedule.weekStartDate);
    final docRef = firestore.collection('weeklySchedules').doc(docId);

    void check(DocumentSnapshot<Map<String, dynamic>> snapshot) {
      if (!snapshot.exists) return;
      final remoteUpdatedAt = snapshot.data()?['updatedAt'] as Timestamp?;
      // Optimistic concurrency: refuse to silently overwrite another
      // admin's changes saved after this editor loaded the document.
      if (remoteUpdatedAt != null && schedule.updatedAt != null) {
        final localLoadedAt = Timestamp.fromDate(schedule.updatedAt!);
        if (remoteUpdatedAt.millisecondsSinceEpoch >
            localLoadedAt.millisecondsSinceEpoch + 2000) {
          throw StateError(
              'CONCURRENT_MODIFICATION: This schedule was changed by '
              'another admin. Reload the week to get their changes, then '
              're-apply yours.');
        }
      }
    }

    final data = schedule.toJson();
    data['updatedAt'] = FieldValue.serverTimestamp();
    if (_transactionsCrash) {
      // The Windows Firestore plugin closes the app inside runTransaction, so
      // the desktop app checks first and then writes (a tiny race window).
      check(await docRef.get(const GetOptions(source: Source.server)));
      await docRef.set(data, SetOptions(merge: true));
    } else {
      await firestore.runTransaction((tx) async {
        check(await tx.get(docRef));
        tx.set(docRef, data, SetOptions(merge: true));
      });
    }
    // The server timestamp is only known after commit: read it back so the
    // editor's next save compares against the real value.
    final saved = await docRef.get(const GetOptions(source: Source.server));
    return (saved.data()?['updatedAt'] as Timestamp?)?.toDate();
  }

  DocumentReference<Map<String, dynamic>> _pendingRef(DateTime weekStart) =>
      firestore
          .collection('weeklySchedules')
          .doc(_docId(weekStart))
          .collection('pending')
          .doc('edits');

  Future<WeeklyScheduleModel?> getPendingEdits(DateTime weekStart) async {
    final doc = await _pendingRef(weekStart).getLive();
    return doc.exists ? WeeklyScheduleModel.fromJson(doc.data()!) : null;
  }

  Future<void> savePendingEdits(WeeklyScheduleModel schedule) async {
    final data = schedule.toJson();
    data['updatedAt'] = FieldValue.serverTimestamp();
    await _pendingRef(schedule.weekStartDate).set(data);
  }

  Future<void> discardPendingEdits(DateTime weekStart) =>
      _pendingRef(weekStart).delete();

  Future<void> archiveVersion(WeeklyScheduleModel schedule) async {
    final docId = _docId(schedule.weekStartDate);
    await firestore
        .collection('weeklySchedules')
        .doc(docId)
        .collection('versions')
        .doc('v${schedule.version}')
        .set(schedule.toJson());
  }

  Future<void> deleteSchedule(String scheduleId) async {
    await firestore.collection('weeklySchedules').doc(scheduleId).delete();
  }

  static bool get _transactionsCrash =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.windows;

  String _docId(DateTime weekStart) {
    return '${weekStart.year}-${weekStart.month}-${weekStart.day}';
  }
}
