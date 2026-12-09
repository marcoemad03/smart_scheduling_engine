import 'package:flutter_test/flutter_test.dart';
import 'package:reception_workforce_scheduler/core/constants/enums.dart';
import 'package:reception_workforce_scheduler/features/employees/domain/entities/employee.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/entities/schedule_entities.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/services/employee_report.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/services/whatsapp_link.dart';

Employee _emp(String id, String first, {bool active = true}) => Employee(
      id: id,
      firstName: first,
      lastName: 'X',
      email: '$id@x.com',
      phone: '',
      hireDate: DateTime(2020),
      maxWeeklyHours: 48,
      preferredAreaIds: const [],
      isActive: active,
    );

ScheduleAssignment _shift(String emp, DateTime day, int from, int to,
        {String area = 'a'}) =>
    ScheduleAssignment(
      id: '$emp-${day.day}-$from',
      employeeId: emp,
      areaId: area,
      scheduledDate: day,
      startDateTime: day.add(Duration(hours: from)),
      endDateTime: day.add(Duration(hours: to)),
      status: AssignmentStatus.draft,
      createdBy: 't',
      updatedBy: 't',
    );

void main() {
  group('normalizeWhatsAppNumber', () {
    test('local Egyptian mobile gets the country code', () {
      expect(normalizeWhatsAppNumber('01012345678'), '201012345678');
      expect(normalizeWhatsAppNumber('0101 234 5678'), '201012345678');
    });
    test('plus and 00 prefixes are kept as international', () {
      expect(normalizeWhatsAppNumber('+20 101 234 5678'), '201012345678');
      expect(normalizeWhatsAppNumber('00201012345678'), '201012345678');
      expect(normalizeWhatsAppNumber('+966 55 123 4567'), '966551234567');
    });
    test('Arabic-Indic digits are understood', () {
      expect(normalizeWhatsAppNumber('٠١٠١٢٣٤٥٦٧٨'), '201012345678');
    });
    test('number without leading zero gets the code; with code stays', () {
      expect(normalizeWhatsAppNumber('1012345678'), '201012345678');
      expect(normalizeWhatsAppNumber('201012345678'), '201012345678');
    });
    test('another country code is honoured', () {
      expect(normalizeWhatsAppNumber('0551234567', countryCode: '966'),
          '966551234567');
    });
    test('garbage and empty are rejected', () {
      expect(normalizeWhatsAppNumber(''), isNull);
      expect(normalizeWhatsAppNumber('abc'), isNull);
      expect(normalizeWhatsAppNumber('12'), isNull);
    });
    test('link encodes the message, Arabic included', () {
      final u = whatsAppUri('201012345678', 'مرحباً 8:00 & 16:00\nشكراً');
      expect(u.host, 'wa.me');
      expect(u.path, '/201012345678');
      expect(u.queryParameters['text'], 'مرحباً 8:00 & 16:00\nشكراً');
    });
  });

  group('buildEmployeeReports', () {
    final monday = DateTime(2026, 12, 7); // a Monday
    test('totals, nights, weekends and off days', () {
      final reports = buildEmployeeReports(
        weekStart: monday,
        employees: [_emp('b', 'Zed'), _emp('a', 'Amr')],
        assignments: [
          _shift('a', monday, 8, 16),
          _shift('a', monday.add(const Duration(days: 5)), 22, 30), // Sat night
          _shift('b', monday.add(const Duration(days: 1)), 8, 12),
        ],
      );
      expect(reports.map((r) => r.employee.id), ['a', 'b']); // sorted by name
      final a = reports.first;
      expect(a.totalHours, 16);
      expect(a.daysWorked, 2);
      expect(a.nightShifts, 1);
      expect(a.weekendShifts, 1);
      expect(a.offDays.length, 5);
      expect(a.shifts.first.startDateTime.isBefore(a.shifts.last.startDateTime),
          isTrue);
    });

    test('inactive employees are skipped, idle ones kept', () {
      final reports = buildEmployeeReports(
        weekStart: monday,
        employees: [_emp('a', 'Amr'), _emp('x', 'Gone', active: false)],
        assignments: const [],
      );
      expect(reports.length, 1);
      expect(reports.single.hasShifts, isFalse);
      expect(reports.single.offDays.length, 7);
    });

    test('fingerprint changes only when the person\'s shifts change', () {
      final base = [_shift('a', monday, 8, 16)];
      final r1 = buildEmployeeReports(
          weekStart: monday, employees: [_emp('a', 'Amr')], assignments: base);
      final same = buildEmployeeReports(
          weekStart: monday,
          employees: [_emp('a', 'Amr')],
          assignments: [...base, _shift('zzz', monday, 8, 16)]);
      final moved = buildEmployeeReports(
          weekStart: monday,
          employees: [_emp('a', 'Amr')],
          assignments: [_shift('a', monday, 9, 17)]);
      expect(r1.single.fingerprint, same.single.fingerprint);
      expect(r1.single.fingerprint, isNot(moved.single.fingerprint));
    });
  });
}
