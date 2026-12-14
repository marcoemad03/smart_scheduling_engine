import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// Free error monitoring that also works on the web (Crashlytics does not):
/// uncaught errors from signed-in users are written to `errorReports`, which
/// admins read on the Change history page. Each distinct error is sent once
/// per session, and at most [_maxPerSession] per session.
class ErrorReporter {
  ErrorReporter(this._db, {String Function()? uid, String? platform})
      : _uid = uid ?? _authUid,
        _platform = platform ?? (kIsWeb ? 'web' : defaultTargetPlatform.name);

  /// The reporter installed at start-up, or null (tests, no Firebase).
  static ErrorReporter? instance;

  final FirebaseFirestore _db;
  final String Function() _uid;
  final String _platform;
  final _sent = <String>{};
  static const _maxPerSession = 10;

  static String _authUid() {
    try {
      return FirebaseAuth.instance.currentUser?.uid ?? '';
    } catch (_) {
      return '';
    }
  }

  /// Hooks into Flutter's and the platform's error handlers, keeping the
  /// existing behaviour (console output) intact.
  void install() {
    instance = this;
    final previous = FlutterError.onError;
    FlutterError.onError = (details) {
      previous?.call(details);
      report(details.exceptionAsString(), details.stack);
    };
    final previousPlatform = PlatformDispatcher.instance.onError;
    PlatformDispatcher.instance.onError = (error, stack) {
      report('$error', stack);
      return previousPlatform?.call(error, stack) ?? false;
    };
  }

  /// Logs an error the user saw, with where it happened: the page, the
  /// operation and (when relevant) the week. Stored in the message itself so
  /// the security rules for `errorReports` stay unchanged.
  Future<void> reportOperation({
    required String page,
    required String operation,
    required String kind,
    required String details,
    String? week,
    StackTrace? stack,
  }) =>
      report(
          '[$page • $operation${week == null ? '' : ' • $week'} • $kind] '
          '$details',
          stack);

  Future<void> report(String message, StackTrace? stack) async {
    final uid = _uid();
    if (uid.isEmpty) return; // rules only accept signed-in reporters
    final key = message.length > 200 ? message.substring(0, 200) : message;
    if (_sent.length >= _maxPerSession || !_sent.add(key)) return;
    String cut(String s, int n) => s.length > n ? s.substring(0, n) : s;
    try {
      await _db.collection('errorReports').add({
        'message': cut(message, 500),
        'stack': cut('${stack ?? ''}', 2000),
        'platform': _platform,
        'uid': uid,
        'at': Timestamp.now(),
      });
    } catch (_) {
      // Reporting must never cause another error.
    }
  }
}
