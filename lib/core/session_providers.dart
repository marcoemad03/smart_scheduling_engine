import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Auth state as a provider. Everything that depends on "who is signed in"
/// must watch this (directly or via the providers below) instead of reading
/// `FirebaseAuth.instance.currentUser` once at creation, otherwise it keeps
/// the previous user's id after a logout/login on the same device.
final authUserProvider = StreamProvider<User?>((ref) {
  try {
    return FirebaseAuth.instance.authStateChanges();
  } catch (_) {
    return Stream<User?>.value(null);
  }
});

/// Bumps on every sign-in and sign-out.
///
/// Every provider that reads or listens to Firestore watches this, so it is
/// rebuilt for the new user: a listener that died with permission-denied
/// while the user switched is never kept, and no page shows the previous
/// user's data or error. (Watching the uid is not enough: signing out and
/// back in as the same user leaves the uid unchanged.)
final authEpochProvider = StateProvider<int>((ref) {
  ref.listen(authUserProvider, (prev, next) {
    if (prev?.valueOrNull?.uid != next.valueOrNull?.uid ||
        next.valueOrNull == null) {
      ref.controller.state++;
    }
  });
  return 0;
});

/// Firebase Auth uid of the signed-in user, or '' when signed out.
final currentUidProvider = Provider<String>((ref) {
  final user = ref.watch(authUserProvider);
  return user.valueOrNull?.uid ?? '';
});

/// The `Employee.id` of the signed-in user.
///
/// Employee documents, schedules and attendance are keyed by `Employee.id`
/// (a UUID), NOT by the auth uid. The link lives in `users/{uid}`
/// (`linkedEmployeeId`, maintained by admins) and is cross-checked against
/// `employees/{id}.authUid`. Falls back to a lookup by `authUid` for accounts
/// created before the link was stored. Emits '' while unresolved/unlinked so
/// consumers never match another person's data by accident.
final linkedEmployeeIdProvider = StreamProvider<String>((ref) {
  ref.watch(authEpochProvider);
  final uid = ref.watch(currentUidProvider);
  if (uid.isEmpty) return Stream<String>.value('');
  final firestore = FirebaseFirestore.instance;

  Future<String> resolve(String linked) async {
    if (linked.isNotEmpty) return linked;
    final byUid = await firestore
        .collection('employees')
        .where('authUid', isEqualTo: uid)
        .limit(1)
        .get();
    if (byUid.docs.isEmpty) return '';
    final data = byUid.docs.first.data();
    return data['employeeId'] as String? ?? byUid.docs.first.id;
  }

  return firestore.collection('users').doc(uid).snapshots().asyncMap(
        (doc) => resolve(doc.data()?['linkedEmployeeId'] as String? ?? ''),
      );
});

/// The stored role in its canonical form: «Admin », "ADMIN" → 'admin'.
/// Null when the value is missing or not text.
String? normalizeRole(Object? value) {
  if (value is! String) return null;
  final r = value.trim().toLowerCase();
  return r.isEmpty ? null : r;
}

/// Role on the signed-in user's login profile: 'admin', 'supervisor',
/// 'employee', or null while loading / signed out.
final currentRoleProvider = StreamProvider<String?>((ref) {
  ref.watch(authEpochProvider);
  final uid = ref.watch(currentUidProvider);
  if (uid.isEmpty) return Stream<String?>.value(null);
  return FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .snapshots()
      .map((d) => normalizeRole(d.data()?['role']));
});

/// Admin pages a supervisor may not open: they change the setup itself.
const supervisorBlockedRoutes = [
  '/admin/areas',
  '/admin/shifts',
  '/admin/staffing',
  '/admin/employees',
  '/admin/settings',
  '/admin/setup',
  '/admin/audit',
];

bool supervisorMayOpen(String path) =>
    !supervisorBlockedRoutes.any((r) => path == r || path.startsWith('$r/'));

/// Synchronous view of [linkedEmployeeIdProvider]: '' until resolved.
final currentEmployeeIdProvider = Provider<String>((ref) {
  return ref.watch(linkedEmployeeIdProvider).valueOrNull ?? '';
});
