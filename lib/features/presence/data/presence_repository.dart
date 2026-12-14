import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reception_workforce_scheduler/core/providers.dart';
import 'package:reception_workforce_scheduler/core/session_providers.dart';
import 'package:reception_workforce_scheduler/features/presence/domain/presence.dart';

/// One entry of today's timeline for an employee (`presenceLog`).
class PresenceLogEntry {
  const PresenceLogEntry(
      {required this.at,
      required this.kind,
      this.inside,
      this.locationOff = false});
  final DateTime at;
  final SightingKind kind;
  final bool? inside;
  final bool locationOff;
}

class PresenceRepository {
  PresenceRepository(this._db);
  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> get _placeDoc =>
      _db.collection('systemSettings').doc('presence');

  Stream<HospitalPlace> watchPlace() =>
      _placeDoc.snapshots().map((s) => HospitalPlace.fromMap(s.data()));

  Future<HospitalPlace> place() async =>
      HospitalPlace.fromMap((await _placeDoc.get()).data());

  Future<void> savePlace(
          {required double lat, required double lng, required int radiusM}) =>
      _placeDoc.set({
        'lat': lat,
        'lng': lng,
        'radiusM':
            radiusM.clamp(HospitalPlace.minRadiusM, HospitalPlace.maxRadiusM),
        'updatedAt': Timestamp.now(),
      }, SetOptions(merge: true));

  Stream<List<Presence>> watchAll() => _db
      .collection('presence')
      .snapshots()
      .map((s) => [for (final d in s.docs) Presence.fromMap(d.id, d.data())]);

  /// Records one reading for [employeeId]: the latest state plus a log line.
  Future<Presence> record({
    required String employeeId,
    required HospitalPlace place,
    required LocationFix? fix,
    required SightingKind kind,
    DateTime? at,
  }) async {
    final now = at ?? DateTime.now();
    final ref = _db.collection('presence').doc(employeeId);
    final snap = await ref.get();
    final previous =
        snap.exists ? Presence.fromMap(snap.id, snap.data()!) : null;
    final next = nextPresence(
        employeeId: employeeId,
        previous: previous,
        at: now,
        place: place,
        fix: fix,
        kind: kind);
    await ref.set(next.toMap());
    await _db.collection('presenceLog').add({
      'employeeId': employeeId,
      'day': next.day,
      'at': now,
      'kind': kind.name,
      'inside': next.inside,
      'locationOff': next.locationOff,
      'lat': fix?.lat,
      'lng': fix?.lng,
      'accuracy': fix?.accuracyM,
    });
    return next;
  }

  /// Today's readings for one employee, oldest first. Two equality filters
  /// need no composite index.
  Future<List<PresenceLogEntry>> today(String employeeId, DateTime now) async {
    final s = await _db
        .collection('presenceLog')
        .where('employeeId', isEqualTo: employeeId)
        .where('day', isEqualTo: dayKey(now))
        .get();
    final out = [
      for (final d in s.docs)
        PresenceLogEntry(
          at: (d.data()['at'] as dynamic)?.toDate() as DateTime? ?? now,
          kind: SightingKind.values.firstWhere(
              (k) => k.name == d.data()['kind'],
              orElse: () => SightingKind.open),
          inside: d.data()['inside'] as bool?,
          locationOff: d.data()['locationOff'] as bool? ?? false,
        ),
    ]..sort((a, b) => a.at.compareTo(b.at));
    return out;
  }
}

final presenceRepositoryProvider = Provider<PresenceRepository>(
    (ref) => PresenceRepository(ref.watch(firebaseFirestoreProvider)));

final hospitalPlaceProvider = StreamProvider<HospitalPlace>((ref) {
  ref.watch(authEpochProvider);
  return ref.watch(presenceRepositoryProvider).watchPlace();
});

final allPresenceProvider = StreamProvider<List<Presence>>((ref) {
  ref.watch(authEpochProvider);
  return ref.watch(presenceRepositoryProvider).watchAll();
});
