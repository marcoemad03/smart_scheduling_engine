import 'package:reception_workforce_scheduler/core/session_providers.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reception_workforce_scheduler/core/providers.dart';
import 'package:reception_workforce_scheduler/features/staffing/domain/staffing_grid.dart';
import 'package:uuid/uuid.dart';

/// A named week of headcounts ("Normal week", "Ramadan", "Eid") that can be
/// applied to any area. Rows are keyed by shift template id; each holds seven
/// counts, Monday first.
class StaffingPattern {
  final String id;
  final String name;
  final Map<String, WeekCounts> rows;

  const StaffingPattern({
    required this.id,
    required this.name,
    required this.rows,
  });

  factory StaffingPattern.fromMap(String id, Map<String, dynamic> d) {
    final raw = d['rows'];
    final rows = <String, WeekCounts>{};
    if (raw is Map) {
      raw.forEach((k, v) {
        if (v is List && v.length == 7) {
          rows['$k'] = [
            for (final n in v)
              ((n as num?)?.toInt() ?? 0).clamp(0, kMaxHeadcount)
          ];
        }
      });
    }
    return StaffingPattern(
        id: id, name: d['name'] as String? ?? '', rows: rows);
  }

  /// Total posts per week, for the list subtitle.
  int get weeklySlots =>
      rows.values.fold(0, (s, r) => s + r.fold(0, (a, b) => a + b));
}

class StaffingPatternsRepository {
  final FirebaseFirestore db;
  const StaffingPatternsRepository(this.db);

  CollectionReference<Map<String, dynamic>> get _col =>
      db.collection('staffingPatterns');

  Stream<List<StaffingPattern>> watch() => _col.snapshots().map((s) => [
        for (final d in s.docs) StaffingPattern.fromMap(d.id, d.data())
      ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase())));

  /// Saves under [name]; a pattern with the same name (any case) is replaced.
  Future<void> save(String name, Map<String, WeekCounts> rows,
      List<StaffingPattern> existing) async {
    final clean = name.trim();
    final same = existing
        .where((p) => p.name.trim().toLowerCase() == clean.toLowerCase())
        .firstOrNull;
    final id = same?.id ?? const Uuid().v4();
    await _col.doc(id).set({
      'name': clean,
      'rows': {
        for (final e in rows.entries)
          if (e.value.any((n) => n > 0)) e.key: e.value,
      },
      'updatedAt': Timestamp.now(),
    });
  }

  Future<void> delete(String id) => _col.doc(id).delete();
}

final staffingPatternsRepositoryProvider = Provider<StaffingPatternsRepository>(
    (ref) => StaffingPatternsRepository(ref.watch(firebaseFirestoreProvider)));

final staffingPatternsProvider = StreamProvider<List<StaffingPattern>>((ref) {
  ref.watch(authEpochProvider);
  return ref.watch(staffingPatternsRepositoryProvider).watch();
});
