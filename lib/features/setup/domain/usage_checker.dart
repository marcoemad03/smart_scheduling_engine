import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reception_workforce_scheduler/core/providers.dart';
import 'package:reception_workforce_scheduler/core/session_providers.dart';
import 'package:reception_workforce_scheduler/features/schedules/data/schedule_adjustments.dart';

/// Where a record (area / shift template) is referenced, so the UI can warn
/// before a delete that would break staffing rules, employees or schedules.
class UsageReport {
  final int staffingRules;
  final int employees;
  final int shifts;

  const UsageReport(
      {this.staffingRules = 0, this.employees = 0, this.shifts = 0});

  bool get inUse => staffingRules + employees + shifts > 0;
}

class UsageChecker {
  final FirebaseFirestore db;
  final String actorId;
  const UsageChecker(this.db, {this.actorId = 'admin'});

  Future<List<Map<String, dynamic>>> _allAssignments() async {
    final snap = await db.collection('weeklySchedules').get();
    return [
      for (final doc in snap.docs)
        for (final a in (doc.data()['assignments'] as List? ?? const []))
          if (a is Map) Map<String, dynamic>.from(a)
    ];
  }

  Future<UsageReport> forArea(String areaId) async {
    final rules = await db
        .collection('staffingRequirements')
        .where('areaId', isEqualTo: areaId)
        .get();
    final people = await db.collection('employees').get();
    final employees = people.docs.where((d) {
      final allowed = d.data()['allowedAreaIds'];
      final preferred = d.data()['preferredAreaIds'];
      return (allowed is List && allowed.contains(areaId)) ||
          (preferred is List && preferred.contains(areaId));
    }).length;
    final shifts =
        (await _allAssignments()).where((a) => a['areaId'] == areaId).length;
    return UsageReport(
        staffingRules: rules.docs.length, employees: employees, shifts: shifts);
  }

  Future<UsageReport> forTemplate(String templateId) async {
    final rules = await db
        .collection('staffingRequirements')
        .where('shiftTemplateId', isEqualTo: templateId)
        .get();
    final shifts = (await _allAssignments())
        .where((a) => a['shiftTemplateId'] == templateId)
        .length;
    return UsageReport(staffingRules: rules.docs.length, shifts: shifts);
  }

  Future<int> shiftsForEmployee(String employeeId) async =>
      (await _allAssignments())
          .where((a) => a['employeeId'] == employeeId)
          .length;

  /// Removes every shift of [employeeId] from all weekly schedules and their
  /// unpublished edits, in transactions that bump `updatedAt` so an open
  /// editor notices (F16). Returns how many shifts were removed.
  Future<int> removeEmployeeShifts(String employeeId) =>
      ScheduleAdjustments(db, actorId: actorId)
          .removeEmployeeShifts(employeeId);
}

final usageCheckerProvider = Provider<UsageChecker>((ref) {
  final uid = ref.watch(currentUidProvider);
  return UsageChecker(ref.watch(firebaseFirestoreProvider),
      actorId: uid.isEmpty ? 'admin' : uid);
});
