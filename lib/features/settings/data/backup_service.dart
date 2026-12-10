import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';

/// Collections a backup contains: everything needed to rebuild the
/// scheduling data. Login profiles, notifications and logs are left out.
const backupCollections = [
  'areas',
  'shiftTemplates',
  'staffingRequirements',
  'staffingPatterns',
  'employees',
  'weeklySchedules',
  'scheduleTemplates',
  'systemSettings',
  'availability',
  'leaveRequests',
  'swapRequests',
  'attendance',
  'shiftResponses',
];

/// Turns Firestore values into plain JSON (timestamps become ISO-8601 UTC).
Object? jsonSafe(Object? v) => switch (v) {
      Timestamp t => t.toDate().toUtc().toIso8601String(),
      DateTime d => d.toUtc().toIso8601String(),
      GeoPoint g => {'lat': g.latitude, 'lng': g.longitude},
      DocumentReference r => r.path,
      Map m => {for (final e in m.entries) '${e.key}': jsonSafe(e.value)},
      Iterable l => [for (final x in l) jsonSafe(x)],
      _ => v,
    };

/// Reads every backed-up collection (and each schedule's version history) into
/// one JSON document.
Future<String> exportBackup(FirebaseFirestore db, {DateTime? now}) async {
  final collections = <String, Object?>{};
  for (final name in backupCollections) {
    final snap = await db.collection(name).get();
    final docs = <String, Object?>{};
    for (final d in snap.docs) {
      docs[d.id] = jsonSafe(d.data());
      if (name == 'weeklySchedules') {
        final versions = await d.reference.collection('versions').get();
        if (versions.docs.isNotEmpty) {
          docs['${d.id}/versions'] = {
            for (final v in versions.docs) v.id: jsonSafe(v.data())
          };
        }
      }
    }
    collections[name] = docs;
  }
  return const JsonEncoder.withIndent(' ').convert({
    'format': 'reception-scheduler-backup',
    'version': 1,
    'exportedAt': (now ?? DateTime.now()).toUtc().toIso8601String(),
    'collections': collections,
  });
}
