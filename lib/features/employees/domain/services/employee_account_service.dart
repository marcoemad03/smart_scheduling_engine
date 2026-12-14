import 'package:reception_workforce_scheduler/core/session_providers.dart';
import 'package:reception_workforce_scheduler/core/firebase_target.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reception_workforce_scheduler/core/providers.dart';

/// Thrown when an auth account cannot be provisioned. [code] is a stable
/// machine-readable code the UI can localize.
class AccountProvisionException implements Exception {
  final String code;
  final String? email;
  AccountProvisionException(this.code, {this.email});

  @override
  String toString() => 'AccountProvisionException($code)';
}

/// Creates Firebase Authentication accounts for employees WITHOUT touching
/// the admin's own session.
///
/// Security notes:
/// - No Admin SDK credentials are embedded in the client.
/// - Passwords are ONLY sent to Firebase Authentication; they are never
///   written to Firestore.
/// - The account is created through a secondary Firebase app instance so
///   the currently signed-in admin is not signed out.
/// - If the email already has an account, the existing UID is reused
///   (no duplicate account is created).
class EmployeeAccountService {
  final FirebaseFirestore firestore;

  /// Secondary app used for provisioning; created lazily.
  FirebaseApp? _provisioningApp;

  EmployeeAccountService({required this.firestore});

  Future<FirebaseAuth> _ensureProvisioningAuth() async {
    final fresh = _provisioningApp == null;
    _provisioningApp ??= await Firebase.initializeApp(
      name: 'employee-provisioning',
      options: appFirebaseOptions,
    );
    final auth = FirebaseAuth.instanceFor(app: _provisioningApp!);
    // Test builds: accounts go to the local copy too, never the real one.
    if (fresh && useFirebaseEmulator) {
      await auth.useAuthEmulator('127.0.0.1', 9099);
    }
    return auth;
  }

  /// Creates (or reuses) the Firebase Auth account for [email].
  /// Returns the Firebase UID.
  Future<String> createOrReuseAccount({
    required String email,
    required String password,
  }) async {
    // Reuse an existing account when the email is already registered.
    final existing = await findUidByEmail(email);
    if (existing != null) return existing;

    final auth = await _ensureProvisioningAuth();
    try {
      final cred = await auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final uid = cred.user!.uid;
      await auth.signOut();
      return uid;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        // A race: the account appeared after our lookup. Try once more.
        final uid = await findUidByEmail(email);
        if (uid != null) return uid;
      }
      throw AccountProvisionException(e.code, email: email);
    } catch (e) {
      throw AccountProvisionException('unknown', email: email);
    } finally {
      try {
        await auth.signOut();
      } catch (_) {}
    }
  }

  /// Looks up an existing login profile by email. Returns its UID or null.
  Future<String?> findUidByEmail(String email) async {
    final snapshot = await firestore
        .collection('users')
        .where('email', isEqualTo: email)
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) return null;
    return snapshot.docs.first.id;
  }

  /// Creates the Firestore login profile for [uid] (role: employee).
  /// An existing profile keeps its role: reusing an admin's account for an
  /// employee record must never demote that admin.
  /// The password is NEVER stored here.
  Future<void> ensureUserProfile({
    required String uid,
    required String email,
    String displayName = '',
    String linkedEmployeeId = '',
  }) async {
    final ref = firestore.collection('users').doc(uid);
    final existing = await ref.get();
    if (existing.exists) {
      await ref.set({
        'email': email,
        if (displayName.isNotEmpty) 'displayName': displayName,
        'linkedEmployeeId': linkedEmployeeId,
      }, SetOptions(merge: true));
      return;
    }
    await ref.set({
      'uid': uid,
      'email': email,
      'role': 'employee',
      'displayName': displayName,
      'linkedEmployeeId': linkedEmployeeId,
      'isActive': true,
      'createdAt': FieldValue.serverTimestamp(),
      'lastLoginAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Stores which `Employee.id` belongs to the login [uid]. Security rules and
  /// the app both resolve "who am I" through this link, and verify it against
  /// `employees/{id}.authUid` (which only admins can write).
  Future<void> linkEmployeeToUser(String uid, String employeeId) async {
    await firestore
        .collection('users')
        .doc(uid)
        .set({'linkedEmployeeId': employeeId}, SetOptions(merge: true));
  }

  /// Repairs missing/outdated links for every employee that has an account.
  /// Safe to run repeatedly; only writes where the stored link differs.
  Future<int> syncAccountLinks() async {
    final employees = await firestore.collection('employees').get();
    var fixed = 0;
    for (final doc in employees.docs) {
      final data = doc.data();
      final uid = data['authUid'] as String? ?? '';
      if (uid.isEmpty) continue;
      final employeeId = data['employeeId'] as String? ?? doc.id;
      final user = await firestore.collection('users').doc(uid).get();
      if (!user.exists) continue;
      if ((user.data()?['linkedEmployeeId'] as String? ?? '') != employeeId) {
        await linkEmployeeToUser(uid, employeeId);
        fixed++;
      }
    }
    return fixed;
  }

  /// Sends a password reset email for an employee's account.
  Future<void> sendPasswordReset(String email) async {
    await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
  }

  /// Returns the auth role stored on the login profile ('admin'/'employee').
  Future<String?> fetchUserRole(String uid) async {
    final doc = await firestore.collection('users').doc(uid).get();
    return doc.data()?['role'] as String?;
  }

  /// Changes the auth role on the login profile. 'admin' grants full
  /// schedule/employee management access; 'employee' revokes it. The router
  /// guards re-evaluate as soon as the profile document changes.
  Future<void> updateUserRole(String uid, String role) async {
    await firestore
        .collection('users')
        .doc(uid)
        .set({'role': role}, SetOptions(merge: true));
  }
}

/// Runs [EmployeeAccountService.syncAccountLinks] once per admin session.
final accountLinksSyncProvider = FutureProvider<int>((ref) async {
  ref.watch(authEpochProvider);
  return ref.read(employeeAccountServiceProvider).syncAccountLinks();
});

final employeeAccountServiceProvider = Provider<EmployeeAccountService>((ref) {
  return EmployeeAccountService(
      firestore: ref.watch(firebaseFirestoreProvider));
});
