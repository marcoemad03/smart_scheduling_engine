import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reception_workforce_scheduler/core/constants/enums.dart';
import 'package:reception_workforce_scheduler/core/session_providers.dart';
import 'package:reception_workforce_scheduler/features/authentication/data/datasources/auth_remote_datasource.dart';

void main() {
  test('a supervisor runs the week but cannot change the setup', () {
    for (final ok in [
      '/admin',
      '/admin/schedules',
      '/admin/builder',
      '/admin/leaves',
      '/admin/swaps',
      '/admin/attendance',
      '/admin/responses',
      '/admin/insights',
      '/admin/help',
    ]) {
      expect(supervisorMayOpen(ok), isTrue, reason: ok);
    }
    for (final blocked in [
      '/admin/areas',
      '/admin/shifts',
      '/admin/staffing',
      '/admin/employees',
      '/admin/employees/123',
      '/admin/settings',
      '/admin/setup',
      '/admin/audit',
    ]) {
      expect(supervisorMayOpen(blocked), isFalse, reason: blocked);
    }
  });

  test('the stored role maps to the right access level', () {
    UserRole roleOf(String r) => UserModel.fromJson({
          'uid': 'u',
          'email': 'e@x.com',
          'role': r,
          'displayName': '',
          'createdAt': Timestamp.now(),
          'lastLoginAt': Timestamp.now(),
          'isActive': true,
        }).toDomain().role;
    expect(roleOf('admin'), UserRole.admin);
    expect(roleOf('supervisor'), UserRole.supervisor);
    expect(roleOf('employee'), UserRole.employee);
    expect(roleOf('anything else'), UserRole.employee);
  });
}
