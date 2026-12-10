import 'package:reception_workforce_scheduler/features/audit/data/audit_log.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:reception_workforce_scheduler/core/providers.dart';
import 'package:reception_workforce_scheduler/core/utils/text_utils.dart';
import 'package:reception_workforce_scheduler/features/setup/domain/employee_import.dart';

/// Writes done by the guided setup. Every method is idempotent: running a step
/// twice never creates duplicates.
class SetupService {
  final FirebaseFirestore db;
  const SetupService(this.db);

  Future<Map<String, String>> _idsByName(
      String collection, String idField) async {
    final snap = await db.collection(collection).get();
    return {
      for (final d in snap.docs)
        normalizeName(d.data()['name'] as String? ?? ''):
            d.data()[idField] as String? ?? d.id
    };
  }

  /// Creates the areas that do not exist yet (matched by name) after the last
  /// one. Returns how many were created.
  Future<int> addAreas(List<({String name, String? icon})> areas) async {
    final existing = await _idsByName('areas', 'areaId');
    final all = await db.collection('areas').get();
    var order = all.docs.fold<int>(
        0,
        (m, d) => ((d.data()['orderIndex'] as int?) ?? 0) > m
            ? (d.data()['orderIndex'] as int)
            : m);
    var created = 0;
    for (final a in areas) {
      final name = a.name.trim();
      if (name.isEmpty || existing.containsKey(normalizeName(name))) continue;
      final id = const Uuid().v4();
      order += 1;
      await db.collection('areas').doc(id).set({
        'areaId': id,
        'name': name,
        'description': '',
        'orderIndex': order,
        'isActive': true,
        'icon': a.icon,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      existing[normalizeName(name)] = id;
      created++;
    }
    if (created > 0) logAudit(db, 'save', 'area', '+$created');
    return created;
  }

  /// Creates the shift templates that do not exist yet (matched by name).
  Future<int> addShifts(
      List<({String name, int start, int duration, int color})> shifts) async {
    final existing = await _idsByName('shiftTemplates', 'templateId');
    var created = 0;
    for (final s in shifts) {
      final name = s.name.trim();
      if (name.isEmpty || existing.containsKey(normalizeName(name))) continue;
      final id = const Uuid().v4();
      await db.collection('shiftTemplates').doc(id).set({
        'templateId': id,
        'name': name,
        'startMinute': s.start,
        'durationMinutes': s.duration,
        'isNightShift': s.start + s.duration > 1440 || s.start >= 1260,
        'colorValue': s.color,
        'isActive': true,
        'createdAt': Timestamp.now(),
        'updatedAt': Timestamp.now(),
      });
      existing[normalizeName(name)] = id;
      created++;
    }
    if (created > 0) logAudit(db, 'save', 'shift', '+$created');
    return created;
  }

  Future<List<({String id, String name})>> loadAreas() async {
    final snap = await db.collection('areas').orderBy('orderIndex').get();
    return [
      for (final d in snap.docs)
        if (d.data()['isActive'] != false)
          (
            id: d.data()['areaId'] as String? ?? d.id,
            name: d.data()['name'] as String? ?? ''
          )
    ];
  }

  Future<List<({String id, String name, int duration})>> loadShifts() async {
    final snap = await db.collection('shiftTemplates').get();
    final list = [
      for (final d in snap.docs)
        if (d.data()['isActive'] != false)
          (
            id: d.data()['templateId'] as String? ?? d.id,
            name: d.data()['name'] as String? ?? '',
            start: (d.data()['startMinute'] as num?)?.toInt() ?? 0,
            duration: (d.data()['durationMinutes'] as num?)?.toInt() ?? 0,
          )
    ]..sort((a, b) => a.start.compareTo(b.start));
    return [
      for (final e in list) (id: e.id, name: e.name, duration: e.duration)
    ];
  }

  /// Current every-day headcount, keyed by area and shift.
  Future<Map<({String areaId, String templateId}), int>>
      loadEveryDayHeadcount() async {
    final snap = await db.collection('staffingRequirements').get();
    final out = <({String areaId, String templateId}), int>{};
    for (final d in snap.docs) {
      final m = d.data();
      if ((m['dayOfWeek'] as num?)?.toInt() != 0) continue;
      out[(
        areaId: m['areaId'] as String? ?? '',
        templateId: m['shiftTemplateId'] as String? ?? ''
      )] = (m['requiredCount'] as num?)?.toInt() ?? 0;
    }
    return out;
  }

  static String ruleId(String areaId, String templateId) =>
      'setup_${areaId}_$templateId';

  /// Sets the every-day headcount for each area/shift pair. A count of 0
  /// removes the rule this step created earlier; other rules are untouched.
  Future<void> saveEveryDayHeadcount(
      Map<({String areaId, String templateId}), int> counts) async {
    for (final e in counts.entries) {
      final id = ruleId(e.key.areaId, e.key.templateId);
      final ref = db.collection('staffingRequirements').doc(id);
      if (e.value <= 0) {
        await ref.delete();
        continue;
      }
      await ref.set({
        'requirementId': id,
        'areaId': e.key.areaId,
        'dayOfWeek': 0,
        'shiftTemplateId': e.key.templateId,
        'requiredCount': e.value,
        'minHoursPerWeek': 0,
        'createdAt': Timestamp.now(),
      });
    }
  }

  /// Creates profile-only employees (no login) from valid [rows]. Codes continue
  /// from the highest existing one.
  Future<int> importEmployees(List<ImportRow> rows) async {
    final valid = rows.where((r) => r.ok).toList();
    if (valid.isEmpty) return 0;
    final snap = await db.collection('employees').get();
    var max = 0;
    for (final d in snap.docs) {
      final digits = int.tryParse((d.data()['employeeCode'] as String? ?? '')
          .replaceAll(RegExp(r'[^0-9]'), ''));
      if (digits != null && digits > max) max = digits;
    }
    var n = 0;
    for (final r in valid) {
      max += 1;
      final id = const Uuid().v4();
      await db.collection('employees').doc(id).set({
        'employeeId': id,
        'firstName': r.firstName,
        'lastName': r.lastName,
        'email': r.email,
        'phone': r.phone,
        'employeeCode': max.toString().padLeft(4, '0'),
        'hireDate': Timestamp.now(),
        'maxWeeklyHours': r.hours,
        'allowedAreaIds': <String>[],
        'preferredAreaIds': <String>[],
        'isActive': true,
        'notes': '',
        'authUid': '',
        'createdAt': Timestamp.now(),
        'updatedAt': Timestamp.now(),
      });
      n++;
    }
    if (n > 0) logAudit(db, 'save', 'employee', '+$n');
    return n;
  }
}

final setupServiceProvider = Provider<SetupService>(
    (ref) => SetupService(ref.watch(firebaseFirestoreProvider)));
