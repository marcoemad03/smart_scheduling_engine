import 'package:firebase_core/firebase_core.dart';

/// What kind of problem stopped an operation. The UI shows a fixed, localized
/// message per kind and never the raw error text.
enum AppErrorKind { offline, permission, conflict, notFound, unknown }

/// The week was saved from somewhere else (another tab, device or admin)
/// after this editor loaded it. Thrown OUTSIDE any Firestore transaction so it
/// reaches the UI as itself on every platform, including the web.
class ScheduleConflictException implements Exception {
  const ScheduleConflictException();

  @override
  String toString() => 'ScheduleConflictException';
}

/// On the web, errors thrown inside Firestore callbacks come back boxed in a
/// JS error ("Dart exception thrown from converted Future…") that keeps the
/// original under `error`. Returns that original, or [e] itself.
Object unwrapError(Object e) {
  Object current = e;
  for (var i = 0; i < 3; i++) {
    if (current is ScheduleConflictException || current is FirebaseException) {
      return current;
    }
    Object? inner;
    try {
      inner = (current as dynamic).error as Object?;
    } catch (_) {
      inner = null;
    }
    if (inner == null || identical(inner, current)) break;
    current = inner;
  }
  return current;
}

AppErrorKind classifyError(Object error) {
  final e = unwrapError(error);
  if (e is ScheduleConflictException) return AppErrorKind.conflict;
  if (e is FirebaseException) {
    switch (e.code) {
      case 'unavailable':
      case 'network-request-failed':
      case 'deadline-exceeded':
        return AppErrorKind.offline;
      case 'permission-denied':
      case 'unauthenticated':
        return AppErrorKind.permission;
      case 'aborted':
      case 'failed-precondition':
        return AppErrorKind.conflict;
      case 'not-found':
        return AppErrorKind.notFound;
    }
    return AppErrorKind.unknown;
  }
  final text = '$error';
  if (text.contains('CONCURRENT_MODIFICATION') ||
      text.contains('ScheduleConflictException')) {
    return AppErrorKind.conflict;
  }
  if (text.contains('permission-denied') ||
      text.contains('PERMISSION_DENIED')) {
    return AppErrorKind.permission;
  }
  if (text.contains('unavailable') ||
      text.contains('network') ||
      text.contains('offline') ||
      text.contains('Failed to fetch')) {
    return AppErrorKind.offline;
  }
  return AppErrorKind.unknown;
}

/// Short technical description for the errors log (never shown to users).
String describeForLog(Object error) {
  final e = unwrapError(error);
  if (e is FirebaseException) return '${e.plugin}/${e.code}: ${e.message}';
  return '$e';
}
