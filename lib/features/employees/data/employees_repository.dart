import 'package:reception_workforce_scheduler/core/session_providers.dart';
import 'package:reception_workforce_scheduler/core/live_reads.dart';
import 'package:reception_workforce_scheduler/features/audit/data/audit_log.dart';
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:reception_workforce_scheduler/core/providers.dart';
import 'package:reception_workforce_scheduler/features/areas/domain/entities/reception_area.dart';
import 'package:reception_workforce_scheduler/features/employees/domain/entities/employee.dart';

class EmployeesViewModel extends StateNotifier<AsyncValue<List<Employee>>> {
  final FirebaseFirestore firestore;
  StreamSubscription? _sub;

  EmployeesViewModel(this.firestore) : super(const AsyncValue.loading()) {
    _sub = firestore
        .collection('employees')
        .snapshots()
        .map(
            (s) => s.docs.map((d) => Employee.fromMap(d.id, d.data())).toList())
        .listen((list) {
      list.sort((a, b) => a.fullName.compareTo(b.fullName));
      state = AsyncValue.data(list);
    }, onError: (e) => state = AsyncValue.error(e, StackTrace.current));
  }

  Future<void> save(Employee e) async {
    await firestore.collection('employees').doc(e.id).set({
      ...e.toFirestoreMap(),
      'hireDate': Timestamp.fromDate(e.hireDate),
      'createdAt': Timestamp.fromDate(e.createdAt),
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    }, SetOptions(merge: true));
    logAudit(firestore, 'save', 'employee', e.fullName);
  }

  /// Hard-deletes the employee profile document. The Firebase Auth account
  /// is intentionally NOT deleted (requires Admin SDK); deactivate the
  /// employee instead to revoke scheduling access.
  Future<void> delete(Employee e) async {
    await firestore.collection('employees').doc(e.id).delete();
    logAudit(firestore, 'delete', 'employee', e.fullName);
    if (e.hasAccount) {
      // Remove the login profile so the account can no longer sign in to
      // this app (the Auth record itself remains but has no profile).
      try {
        await firestore.collection('users').doc(e.authUid).delete();
      } catch (_) {
        // Profile doc may not exist; the employee record removal is primary.
      }
    }
  }

  Future<void> setActive(Employee e, bool active) async {
    await save(e.copyWith(isActive: active));
  }

  Future<String> nextEmployeeCode() async {
    final snapshot = await firestore
        .collection('employees')
        .orderBy('createdAt', descending: true)
        .limit(200)
        .get();
    var max = 0;
    for (final doc in snapshot.docs) {
      final code = doc.data()['employeeCode'] as String? ?? '';
      final digits = int.tryParse(code.replaceAll(RegExp(r'[^0-9]'), ''));
      if (digits != null && digits > max) max = digits;
    }
    return (max + 1).toString().padLeft(4, '0');
  }

  Future<List<ReceptionArea>> loadAreas() async {
    final snapshot =
        await firestore.collection('areas').orderBy('orderIndex').getLive();
    return snapshot.docs.map((doc) {
      final d = doc.data();
      return ReceptionArea(
        areaId: d['areaId'] as String? ?? doc.id,
        name: d['name'] as String? ?? '',
        description: d['description'] as String? ?? '',
        orderIndex: d['orderIndex'] as int? ?? 0,
        isActive: d['isActive'] as bool? ?? true,
      );
    }).toList();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

final employeesViewModelProvider =
    StateNotifierProvider<EmployeesViewModel, AsyncValue<List<Employee>>>(
        (ref) {
  ref.watch(authEpochProvider);
  return EmployeesViewModel(ref.watch(firebaseFirestoreProvider));
});

final newEmployeeIdProvider = Provider<String>((ref) => const Uuid().v4());

/// employeeId -> full name, for screens that only hold ids (leaves, swaps,
/// attendance). Empty until the employee list has loaded.
final employeeNamesProvider = Provider<Map<String, String>>((ref) {
  final list = ref.watch(employeesViewModelProvider).valueOrNull ?? const [];
  return {for (final e in list) e.id: e.fullName};
});

/// Display name for [employeeId]; falls back to a short, range-safe id.
String employeeLabel(Map<String, String> names, String employeeId) {
  final name = names[employeeId];
  if (name != null && name.trim().isNotEmpty) return name;
  return employeeId.length <= 8 ? employeeId : employeeId.substring(0, 8);
}
