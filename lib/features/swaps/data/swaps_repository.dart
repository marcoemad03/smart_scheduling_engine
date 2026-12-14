import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:reception_workforce_scheduler/features/notifications/data/notify.dart';
import 'package:reception_workforce_scheduler/core/session_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:reception_workforce_scheduler/core/providers.dart';
import 'package:reception_workforce_scheduler/features/swaps/domain/entities/swap_request.dart';

class SwapRemoteDataSource {
  final FirebaseFirestore firestore;
  SwapRemoteDataSource({required this.firestore});

  Stream<List<SwapRequest>> watchMine(String employeeId) {
    return firestore
        .collection('swapRequests')
        .where('requestingEmployeeId', isEqualTo: employeeId)
        .snapshots()
        .map((s) => s.docs.map((d) => _fromDoc(d.id, d.data())).toList());
  }

  Stream<List<SwapRequest>> watchAll() {
    return firestore
        .collection('swapRequests')
        .orderBy('createdAt', descending: true)
        .limit(200)
        .snapshots()
        .map((s) => s.docs.map((d) => _fromDoc(d.id, d.data())).toList());
  }

  Future<void> add(SwapRequest request) async {
    await firestore
        .collection('swapRequests')
        .doc(request.swapId)
        .set(_toMap(request));
  }

  Future<void> updateStatus(String swapId, String status, String actedBy,
      {String? targetEmployeeId, String adminNotes = ''}) async {
    await firestore.collection('swapRequests').doc(swapId).update({
      'status': status,
      'adminNotes': adminNotes,
      if (targetEmployeeId != null) 'targetEmployeeId': targetEmployeeId,
      'actedBy': actedBy,
      'actedAt': Timestamp.fromDate(DateTime.now()),
    });
  }

  SwapRequest _fromDoc(String id, Map<String, dynamic> d) {
    return SwapRequest(
      swapId: d['swapId'] as String? ?? id,
      requestingEmployeeId: d['requestingEmployeeId'] as String? ?? '',
      targetEmployeeId: d['targetEmployeeId'] as String? ?? '',
      assignmentId: d['assignmentId'] as String? ?? '',
      preferredDatetime: d['preferredDatetime'] != null
          ? (d['preferredDatetime'] as Timestamp).toDate()
          : DateTime.now(),
      status: SwapStatus.values.firstWhere(
          (e) => e.name == (d['status'] as String? ?? 'pending'),
          orElse: () => SwapStatus.pending),
      notes: d['notes'] as String? ?? '',
      adminNotes: d['adminNotes'] as String? ?? '',
      actedBy: d['actedBy'] as String? ?? '',
      actedAt: d['actedAt'] != null
          ? (d['actedAt'] as Timestamp).toDate()
          : DateTime(2000),
      createdAt: d['createdAt'] != null
          ? (d['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> _toMap(SwapRequest r) => {
        'swapId': r.swapId,
        'requestingEmployeeId': r.requestingEmployeeId,
        'targetEmployeeId': r.targetEmployeeId,
        'assignmentId': r.assignmentId,
        'preferredDatetime': Timestamp.fromDate(r.preferredDatetime),
        'status': r.status.name,
        'notes': r.notes,
        'adminNotes': r.adminNotes,
        'actedBy': r.actedBy,
        'actedAt': r.actedAt.isAfter(DateTime(2024))
            ? Timestamp.fromDate(r.actedAt)
            : null,
        'createdAt': Timestamp.fromDate(r.createdAt),
      };
}

class SwapViewModel extends StateNotifier<AsyncValue<List<SwapRequest>>> {
  final SwapRemoteDataSource dataSource;
  final String employeeId;
  final bool adminMode;

  /// Who records decisions (the signed-in manager's uid).
  final String actorId;

  SwapViewModel(this.dataSource,
      {required this.employeeId,
      required this.adminMode,
      this.actorId = 'admin'})
      : super(const AsyncValue.loading()) {
    _sub =
        (adminMode ? dataSource.watchAll() : dataSource.watchMine(employeeId))
            .listen((list) {
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      state = AsyncValue.data(list);
    }, onError: (Object e, StackTrace st) => state = AsyncValue.error(e, st));
  }

  StreamSubscription<List<SwapRequest>>? _sub;

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<void> submit({
    required String assignmentId,
    required DateTime shiftStart,
    String targetEmployeeId = '',
    String notes = '',
  }) async {
    await dataSource.add(SwapRequest(
      swapId: const Uuid().v4(),
      requestingEmployeeId: employeeId,
      targetEmployeeId: targetEmployeeId,
      assignmentId: assignmentId,
      preferredDatetime: shiftStart,
      status: SwapStatus.pending,
      notes: notes,
      adminNotes: '',
      actedBy: '',
      actedAt: DateTime(2000),
      createdAt: DateTime.now(),
    ));
  }

  /// Records the decision. On approval, [targetEmployeeId] is the colleague
  /// who now has the shift (the schedule is changed before this is called).
  Future<void> act({
    required String swapId,
    required bool approve,
    String? targetEmployeeId,
    String adminNotes = '',
  }) async {
    await dataSource.updateStatus(
      swapId,
      approve ? SwapStatus.approved.name : SwapStatus.rejected.name,
      actorId,
      targetEmployeeId: targetEmployeeId,
      adminNotes: adminNotes,
    );
    notifySwapDecision(dataSource.firestore, swapId, approve);
  }
}

final mySwapsViewModelProvider =
    StateNotifierProvider<SwapViewModel, AsyncValue<List<SwapRequest>>>((ref) {
  ref.watch(authEpochProvider);
  return SwapViewModel(
    SwapRemoteDataSource(firestore: ref.watch(firebaseFirestoreProvider)),
    employeeId: ref.watch(currentEmployeeIdProvider),
    adminMode: false,
  );
});

final adminSwapsViewModelProvider =
    StateNotifierProvider<SwapViewModel, AsyncValue<List<SwapRequest>>>((ref) {
  ref.watch(authEpochProvider);
  return SwapViewModel(
    SwapRemoteDataSource(firestore: ref.watch(firebaseFirestoreProvider)),
    employeeId: '',
    adminMode: true,
    actorId: ref.watch(currentUidProvider).isEmpty
        ? 'admin'
        : ref.watch(currentUidProvider),
  );
});
