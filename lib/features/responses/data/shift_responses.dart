import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reception_workforce_scheduler/core/providers.dart';
import 'package:reception_workforce_scheduler/core/session_providers.dart';

enum ShiftResponseStatus { confirmed, declined }

/// An employee's answer to a published shift. Stored apart from the schedule
/// (`shiftResponses/{assignmentId}_{employeeId}`) so employees never need write
/// access to the schedule document, and can only write under their own id.
class ShiftResponse {
  final String assignmentId;
  final String employeeId;
  final ShiftResponseStatus status;
  final String note;
  final DateTime respondedAt;

  /// Start of the shift that was answered. A moved shift needs a new answer.
  final DateTime? shiftStart;

  const ShiftResponse({
    required this.assignmentId,
    required this.employeeId,
    required this.status,
    this.note = '',
    required this.respondedAt,
    this.shiftStart,
  });

  factory ShiftResponse.fromMap(String id, Map<String, dynamic> d) {
    final raw = d['respondedAt'];
    final start = d['shiftStart'];
    return ShiftResponse(
      assignmentId: d['assignmentId'] as String? ?? id,
      employeeId: d['employeeId'] as String? ?? '',
      status: d['status'] == 'declined'
          ? ShiftResponseStatus.declined
          : ShiftResponseStatus.confirmed,
      note: d['note'] as String? ?? '',
      respondedAt: raw is Timestamp ? raw.toDate() : DateTime.now(),
      shiftStart: start is Timestamp ? start.toDate() : null,
    );
  }

  Map<String, dynamic> toMap() => {
        'assignmentId': assignmentId,
        'employeeId': employeeId,
        'status': status.name,
        'note': note,
        'respondedAt': Timestamp.fromDate(respondedAt),
        if (shiftStart != null) 'shiftStart': Timestamp.fromDate(shiftStart!),
      };
}

class ShiftResponsesRepository {
  final FirebaseFirestore db;
  const ShiftResponsesRepository(this.db);

  CollectionReference<Map<String, dynamic>> get _col =>
      db.collection('shiftResponses');

  Future<void> respond({
    required String assignmentId,
    required String employeeId,
    required ShiftResponseStatus status,
    required DateTime shiftStart,
    String note = '',
  }) {
    return _col.doc('${assignmentId}_$employeeId').set(ShiftResponse(
          assignmentId: assignmentId,
          employeeId: employeeId,
          status: status,
          note: note.trim(),
          respondedAt: DateTime.now(),
          shiftStart: shiftStart,
        ).toMap());
  }

  Stream<Map<String, ShiftResponse>> watchForEmployee(String employeeId) {
    return _col.where('employeeId', isEqualTo: employeeId).snapshots().map((s) {
      final list = [
        for (final d in s.docs) ShiftResponse.fromMap(d.id, d.data())
      ];
      return {for (final r in list) r.assignmentId: r};
    });
  }

  Stream<List<ShiftResponse>> watchAll() {
    return _col.snapshots().map((s) {
      final list = [
        for (final d in s.docs) ShiftResponse.fromMap(d.id, d.data())
      ]..sort((a, b) => b.respondedAt.compareTo(a.respondedAt));
      return list;
    });
  }
}

final shiftResponsesRepositoryProvider = Provider<ShiftResponsesRepository>(
    (ref) => ShiftResponsesRepository(ref.watch(firebaseFirestoreProvider)));

/// The signed-in employee's own responses, keyed by assignment id.
final myShiftResponsesProvider =
    StreamProvider<Map<String, ShiftResponse>>((ref) {
  final id = ref.watch(currentEmployeeIdProvider);
  if (id.isEmpty) return Stream.value(const {});
  return ref.watch(shiftResponsesRepositoryProvider).watchForEmployee(id);
});

/// Every response (admin).
final allShiftResponsesProvider = StreamProvider<List<ShiftResponse>>(
    (ref) => ref.watch(shiftResponsesRepositoryProvider).watchAll());
