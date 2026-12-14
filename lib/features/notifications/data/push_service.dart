import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reception_workforce_scheduler/core/providers.dart';
import 'package:reception_workforce_scheduler/core/session_providers.dart';

/// Where push notifications stand on this device.
enum PushStatus {
  /// This browser/app cannot receive them (Windows app, old browser, or an
  /// iPhone where the site was not added to the Home Screen).
  unsupported,

  /// Supported but the person has not turned them on yet.
  off,

  /// Turned on: this device's address is saved for the reminder sender.
  on,

  /// The person (or the browser) blocked them; only browser settings can undo it.
  blocked,
}

/// Push works in the web app (installed or in a browser tab). The Windows app
/// has no push channel.
class PushService {
  PushService(this._db, this._messaging);

  final FirebaseFirestore _db;
  final FirebaseMessaging? _messaging;

  Future<PushStatus> status() async {
    final m = _messaging;
    if (m == null || !kIsWeb) return PushStatus.unsupported;
    try {
      if (!await m.isSupported()) return PushStatus.unsupported;
      final s = await m.getNotificationSettings();
      return switch (s.authorizationStatus) {
        AuthorizationStatus.authorized ||
        AuthorizationStatus.provisional =>
          PushStatus.on,
        AuthorizationStatus.denied => PushStatus.blocked,
        _ => PushStatus.off,
      };
    } catch (_) {
      return PushStatus.unsupported;
    }
  }

  /// Asks the browser for permission (must follow a tap) and saves the token.
  Future<PushStatus> enable(String employeeId) async {
    final m = _messaging;
    if (m == null) return PushStatus.unsupported;
    try {
      final s = await m.requestPermission();
      if (s.authorizationStatus == AuthorizationStatus.denied) {
        return PushStatus.blocked;
      }
      if (s.authorizationStatus != AuthorizationStatus.authorized &&
          s.authorizationStatus != AuthorizationStatus.provisional) {
        return PushStatus.off;
      }
      await saveToken(employeeId);
      return PushStatus.on;
    } catch (_) {
      return PushStatus.unsupported;
    }
  }

  /// Tokens change from time to time; re-saving on each visit keeps the
  /// sender's list current. Does nothing unless permission was granted.
  Future<void> saveToken(String employeeId) async {
    final m = _messaging;
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    if (m == null || employeeId.isEmpty || uid.isEmpty) return;
    final token = await m.getToken();
    if (token == null || token.isEmpty) return;
    await _db.collection('pushTokens').doc(token).set({
      'uid': uid,
      'platform': 'web',
      'updatedAt': Timestamp.now(),
    });
  }
}

extension PushTest on PushService {
  /// Asks the server-side sender to push a test message to this user's
  /// devices on its next run (every ~5 minutes), proving real delivery.
  Future<void> requestServerTest(String title, String body) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    if (uid.isEmpty) throw StateError('not signed in');
    return _db.collection('pushTests').doc(uid).set({
      'title': title,
      'body': body,
      'at': Timestamp.now(),
    });
  }
}

final pushServiceProvider = Provider<PushService>((ref) {
  FirebaseMessaging? messaging;
  if (kIsWeb) {
    try {
      messaging = FirebaseMessaging.instance;
    } catch (_) {
      messaging = null; // Firebase not initialised (tests, offline start)
    }
  }
  return PushService(ref.watch(firebaseFirestoreProvider), messaging);
});

final pushStatusProvider = FutureProvider<PushStatus>((ref) {
  ref.watch(authEpochProvider);
  return ref.watch(pushServiceProvider).status();
});

/// Watched by the employee shell: re-saves the token once per session when
/// notifications are already on.
final pushTokenSyncProvider = FutureProvider<void>((ref) async {
  final employeeId = ref.watch(currentEmployeeIdProvider);
  if (employeeId.isEmpty) return;
  final service = ref.watch(pushServiceProvider);
  if (await service.status() != PushStatus.on) return;
  try {
    await service.saveToken(employeeId);
  } catch (_) {
    // Next visit will try again.
  }
});
