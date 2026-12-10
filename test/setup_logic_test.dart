import 'package:flutter_test/flutter_test.dart';
import 'package:reception_workforce_scheduler/features/areas/domain/entities/reception_area.dart';
import 'package:reception_workforce_scheduler/features/employees/domain/entities/employee.dart';
import 'package:reception_workforce_scheduler/features/setup/domain/employee_import.dart';
import 'package:reception_workforce_scheduler/features/setup/domain/readiness.dart';
import 'package:reception_workforce_scheduler/features/setup/domain/starter_pack.dart';
import 'package:reception_workforce_scheduler/features/shifts/domain/entities/shift_template.dart';
import 'package:reception_workforce_scheduler/features/staffing/domain/entities/staffing_requirement.dart';

Employee _emp(String id, String first,
        {String email = '', String phone = '', double hours = 40}) =>
    Employee(
      id: id,
      firstName: first,
      lastName: 'X',
      email: email,
      phone: phone,
      hireDate: DateTime(2026),
      maxWeeklyHours: hours,
      isActive: true,
    );

void main() {
  group('employee import', () {
    test('reads a pasted Excel block with a header row', () {
      final rows = parseEmployeeImport(
        'Name\tPhone\tEmail\tHours\nMona Ali\t01001234567\tmona@x.com\t40\nOmar Samy\t01112345678\t\t30',
        existing: const [],
      );
      expect(rows, hasLength(2));
      expect(rows.every((r) => r.ok), isTrue);
      expect(rows.first.firstName, 'Mona');
      expect(rows.first.lastName, 'Ali');
      expect(rows.last.hours, 30);
    });

    test('works without a header and with Arabic headers and digits', () {
      final a = parseEmployeeImport('منى علي, 01001234567', existing: const []);
      expect(a.single.ok, isTrue);
      expect(a.single.firstName, 'منى');
      final b = parseEmployeeImport(
        'الاسم,الموبايل,البريد,الساعات\nأحمد حسن,01001234567,,٣٠',
        existing: const [],
      );
      expect(b.single.hours, 30);
    });

    test('flags missing name, bad email, bad hours', () {
      final rows = parseEmployeeImport(
        ',0100,\nA B,,not-an-email\nC D,,,500',
        existing: const [],
      );
      expect(rows[0].errors, contains(ImportError.missingName));
      expect(rows[1].errors, contains(ImportError.badEmail));
      expect(rows[2].errors, contains(ImportError.badHours));
    });

    test('flags people who already exist or repeat in the paste', () {
      final rows = parseEmployeeImport(
        'Mona X,,mona@x.com\nNew One,,\nNew One,,',
        existing: [_emp('1', 'Mona', email: 'mona@x.com')],
      );
      expect(rows[0].errors, contains(ImportError.duplicate));
      expect(rows[1].ok, isTrue);
      expect(rows[2].errors, contains(ImportError.duplicate));
    });

    test('a bad phone is a warning, not an error, and is dropped', () {
      final rows = parseEmployeeImport('A B, abc', existing: const []);
      expect(rows.single.ok, isTrue);
      expect(rows.single.warnings, contains(ImportWarning.badPhone));
      expect(rows.single.phone, isEmpty);
    });

    test('caps the number of rows', () {
      final text =
          List.generate(kMaxImportRows + 50, (i) => 'P$i Q$i').join('\n');
      expect(parseEmployeeImport(text, existing: const []),
          hasLength(kMaxImportRows));
    });
  });

  group('starter pack', () {
    test('headcount matches by English and Arabic names', () {
      expect(packHeadcountFor('Emergency', 'Morning'), 2);
      expect(packHeadcountFor('الطوارئ', 'ليلي'), 1);
      expect(packHeadcountFor('Unknown', 'Morning'), 0);
    });

    test('the night shift is flagged overnight', () {
      expect(
          hospitalShifts.firstWhere((s) => s.key == 'night').isNight, isTrue);
      expect(hospitalShifts.firstWhere((s) => s.key == 'morning').isNight,
          isFalse);
    });
  });

  group('readiness', () {
    final area = ReceptionArea(
        areaId: 'a1',
        name: 'ER',
        description: '',
        orderIndex: 1,
        isActive: true);
    final shift = ShiftTemplateEntity(
      templateId: 't1',
      name: 'Morning',
      startMinute: 480,
      durationMinutes: 480,
      isNightShift: false,
      colorValue: 0xFF2196F3,
      isActive: true,
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    );
    StaffingRequirementEntity rule(
            {String a = 'a1', String t = 't1', int day = 0, int n = 2}) =>
        StaffingRequirementEntity(
            requirementId: '$a$t$day',
            areaId: a,
            dayOfWeek: day,
            shiftTemplateId: t,
            requiredCount: n);

    test('healthy setup reports nothing', () {
      final issues = evaluateReadiness(
        areas: [area],
        templates: [shift],
        rules: [rule(n: 1)],
        employees: [
          for (var i = 0; i < 6; i++) _emp('$i', 'E$i', phone: '0100')
        ],
      );
      expect(issues, isEmpty);
    });

    test('finds broken rules, bare areas, shortfall and missing phones', () {
      final issues = evaluateReadiness(
        areas: [
          area,
          ReceptionArea(
              areaId: 'a2',
              name: 'Lab',
              description: '',
              orderIndex: 2,
              isActive: true)
        ],
        templates: [shift],
        rules: [rule(n: 5), rule(t: 'gone')],
        employees: [_emp('1', 'A', hours: 20)],
      );
      final types = issues.map((i) => i.type).toSet();
      expect(types, contains(ReadinessType.brokenRules));
      expect(types, contains(ReadinessType.areasWithoutRules));
      expect(types, contains(ReadinessType.capacityShortfall));
      expect(types, contains(ReadinessType.employeesWithoutPhone));
      final cap =
          issues.firstWhere((i) => i.type == ReadinessType.capacityShortfall);
      expect(cap.count, 5 * 7 * 8);
      expect(cap.other, 20);
    });
  });
}
