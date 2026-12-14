import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reception_workforce_scheduler/core/constants/enums.dart';
import 'package:reception_workforce_scheduler/core/session_providers.dart';
import 'package:reception_workforce_scheduler/features/authentication/data/datasources/auth_remote_datasource.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:reception_workforce_scheduler/features/employees/domain/services/employee_account_service.dart';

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

  test('linking an admin\'s account to an employee keeps them admin', () async {
    final db = FakeFirebaseFirestore();
    await db
        .collection('users')
        .doc('u1')
        .set({'role': 'admin', 'email': 'a@x.com'});
    await EmployeeAccountService(firestore: db).ensureUserProfile(
        uid: 'u1',
        email: 'a@x.com',
        displayName: 'Ereny',
        linkedEmployeeId: 'e1');
    final data = (await db.collection('users').doc('u1').get()).data()!;
    expect(data['role'], 'admin');
    expect(data['linkedEmployeeId'], 'e1');
  });

  test('a brand-new account starts as employee', () async {
    final db = FakeFirebaseFirestore();
    await EmployeeAccountService(firestore: db)
        .ensureUserProfile(uid: 'u2', email: 'b@x.com');
    expect((await db.collection('users').doc('u2').get()).data()!['role'],
        'employee');
  });

  test('a hand-edited profile still reads as admin', () {
    expect(normalizeRole(' Admin '), 'admin');
    expect(normalizeRole(null), isNull);
    final user = UserModel.fromJson({'role': 'ADMIN', 'email': 'e@x.com'});
    expect(user.toDomain().role, UserRole.admin);
  });
}
