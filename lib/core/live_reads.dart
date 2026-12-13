import 'dart:async';
import 'dart:collection';

import 'package:cloud_firestore/cloud_firestore.dart';

/// Shared, always-fresh reads that cost Firestore reads only once.
///
/// A plain `.get()` is billed every time a screen opens. [LiveReads] instead
/// keeps one snapshot listener per query for the rest of the session and
/// answers later reads from it: the first read is billed, after that only
/// documents that actually change are. With the persistent cache (see
/// main.dart) a reload within 30 minutes also bills only the changes.
///
/// Use it for data many screens read again and again (employees, areas,
/// shifts, settings, weeks). Keep `.get(Source.server)` for checks that must
/// hit the server, such as the concurrent-edit check before a save.
abstract final class LiveReads {
  /// Listeners kept open at once; the least recently used one is closed.
  static const maxListeners = 40;

  static final LinkedHashMap<String, _Live<Object>> _live = LinkedHashMap();

  /// Closes every listener (call on sign-out: the next user starts fresh).
  static void reset() {
    for (final l in _live.values) {
      l.close();
    }
    _live.clear();
  }

  static Future<QuerySnapshot<Map<String, dynamic>>> query(
      Query<Map<String, dynamic>> q) {
    final path = q is CollectionReference<Map<String, dynamic>> ? q.path : '';
    final key = '${identityHashCode(q.firestore)}:q:$path:${q.parameters}';
    return _get(key, () => q.snapshots(includeMetadataChanges: true),
        (v) => v.metadata.isFromCache);
  }

  static Future<DocumentSnapshot<Map<String, dynamic>>> doc(
      DocumentReference<Map<String, dynamic>> ref) {
    return _get(
        '${identityHashCode(ref.firestore)}:d:${ref.path}',
        () => ref.snapshots(includeMetadataChanges: true),
        (v) => v.metadata.isFromCache);
  }

  static Future<T> _get<T extends Object>(
      String key, Stream<T> Function() open, bool Function(T) fromCache) {
    final existing = _live.remove(key);
    if (existing != null && !existing.failed) {
      _live[key] = existing; // mark as most recently used
      return existing.latest().then((v) => v as T);
    }
    existing?.close();
    final live = _Live<T>(open(), fromCache);
    _live[key] = live;
    while (_live.length > maxListeners) {
      final oldest = _live.keys.first;
      _live.remove(oldest)?.close();
    }
    return live.latest();
  }
}

class _Live<T extends Object> {
  _Live(Stream<T> stream, bool Function(T) fromCache) {
    // The first answer waits for the server, like get(); offline, the cached
    // copy is used after a few seconds instead of waiting forever.
    _offline = Timer(const Duration(seconds: 6), () {
      final v = _value;
      if (v != null && !_first.isCompleted) _first.complete(v);
    });
    _sub = stream.listen(
      (v) {
        _value = v;
        if (!fromCache(v) && !_first.isCompleted) {
          _offline?.cancel();
          _first.complete(v);
        }
      },
      onError: (Object e, StackTrace s) {
        failed = true;
        if (!_first.isCompleted) _first.completeError(e, s);
        _sub?.cancel();
      },
    );
  }

  StreamSubscription<T>? _sub;
  Timer? _offline;
  final _first = Completer<T>();
  T? _value;
  bool failed = false;

  Future<T> latest() {
    final v = _value;
    return _first.isCompleted && v != null ? Future.value(v) : _first.future;
  }

  void close() {
    _offline?.cancel();
    _sub?.cancel();
  }
}

extension LiveQuery on Query<Map<String, dynamic>> {
  /// Like `get()`, but served from a shared live listener (see [LiveReads]).
  Future<QuerySnapshot<Map<String, dynamic>>> getLive() =>
      LiveReads.query(this);
}

extension LiveDoc on DocumentReference<Map<String, dynamic>> {
  /// Like `get()`, but served from a shared live listener (see [LiveReads]).
  Future<DocumentSnapshot<Map<String, dynamic>>> getLive() =>
      LiveReads.doc(this);
}
