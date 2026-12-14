import 'package:reception_workforce_scheduler/core/live_reads.dart';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:reception_workforce_scheduler/core/errors/app_error.dart';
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

  /// The week and its pending edits straight from the server (never a cached
  /// or shared listener copy): used to recover from a save conflict.
  Future<(WeeklyScheduleModel?, WeeklyScheduleModel?)> getLatestFromServer(
      DateTime weekStart) async {
    const server = GetOptions(source: Source.server);
    final doc = await firestore
        .collection('weeklySchedules')
        .doc(_docId(weekStart))
        .get(server);
    final week = doc.exists ? WeeklyScheduleModel.fromJson(doc.data()!) : null;
    WeeklyScheduleModel? pending;
    if (week != null) {
      final p = await _pendingRef(weekStart).get(server);
      pending = p.exists ? WeeklyScheduleModel.fromJson(p.data()!) : null;
    }
    return (week, pending);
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

    // Optimistic concurrency: refuse to silently overwrite changes saved
    // from somewhere else after this editor loaded the document. The check
    // RETURNS its verdict: an error thrown inside runTransaction reaches the
    // web UI as an unreadable boxed JS error.
    bool isStale(DocumentSnapshot<Map<String, dynamic>> snapshot) =>
        isRemoteNewer(
          remote: (snapshot.data()?['updatedAt'] as Timestamp?)?.toDate(),
          loaded: schedule.updatedAt,
          exists: snapshot.exists,
        );

    final data = schedule.toJson();
    data['updatedAt'] = FieldValue.serverTimestamp();
    bool written;
    if (transactionsCrash) {
      // The Windows Firestore plugin closes the app inside runTransaction, so
      // the desktop app checks first and then writes (a tiny race window).
      written =
          !isStale(await docRef.get(const GetOptions(source: Source.server)));
      if (written) await docRef.set(data, SetOptions(merge: true));
    } else {
      written = await firestore.runTransaction<bool>((tx) async {
        if (isStale(await tx.get(docRef))) return false;
        tx.set(docRef, data, SetOptions(merge: true));
        return true;
      });
    }
    if (!written) throw const ScheduleConflictException();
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

  /// True when the stored week was saved after the editor loaded it
  /// (2 seconds of slack for clock rounding). A week the editor never loaded
  /// (`loaded` null) or one that does not exist yet is never stale.
  @visibleForTesting
  static bool isRemoteNewer(
      {required DateTime? remote,
      required DateTime? loaded,
      required bool exists}) {
    if (!exists || remote == null || loaded == null) return false;
    return remote.millisecondsSinceEpoch > loaded.millisecondsSinceEpoch + 2000;
  }

  /// The Windows Firestore plugin closes the app inside runTransaction.
  static bool get transactionsCrash =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.windows;

  String _docId(DateTime weekStart) {
    return '${weekStart.year}-${weekStart.month}-${weekStart.day}';
  }
}
