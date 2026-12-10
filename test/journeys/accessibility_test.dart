// Every admin screen must survive a phone with very large text, in both
// languages, without overflowing.
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reception_workforce_scheduler/core/providers.dart';
import 'package:reception_workforce_scheduler/core/theme/app_theme.dart';
import 'package:reception_workforce_scheduler/features/areas/presentation/pages/area_management_page.dart';
import 'package:reception_workforce_scheduler/features/audit/data/audit_log.dart';
import 'package:reception_workforce_scheduler/features/audit/presentation/audit_page.dart';
import 'package:reception_workforce_scheduler/features/employees/presentation/pages/employee_list_page.dart';
import 'package:reception_workforce_scheduler/features/insights/presentation/insights_page.dart';
import 'package:reception_workforce_scheduler/features/responses/presentation/shift_responses_page.dart';
import 'package:reception_workforce_scheduler/features/setup/presentation/setup_wizard_page.dart';
import 'package:reception_workforce_scheduler/features/shifts/presentation/pages/shift_template_page.dart';
import 'package:reception_workforce_scheduler/features/staffing/presentation/pages/staffing_requirements_page.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';

Future<FakeFirebaseFirestore> _seeded() async {
  final db = FakeFirebaseFirestore();
  await db.collection('areas').doc('a1').set({
    'areaId': 'a1',
    'name': 'Emergency reception desk',
    'description': 'Main building',
    'orderIndex': 1,
    'isActive': true,
  });
  await db.collection('shiftTemplates').doc('t1').set({
    'templateId': 't1',
    'name': 'Morning',
    'startMinute': 420,
    'durationMinutes': 480,
    'isNightShift': false,
    'colorValue': 0xFF2196F3,
    'isActive': true,
    'createdAt': Timestamp.now(),
  });
  await db.collection('employees').doc('e1').set({
    'employeeId': 'e1',
    'firstName': 'Abdelrahman',
    'lastName': 'Abdelmoneim',
    'email': 'abdelrahman.abdelmoneim@example.com',
    'phone': '01001234567',
    'employeeCode': '0001',
    'hireDate': Timestamp.now(),
    'maxWeeklyHours': 48,
    'isActive': true,
    'createdAt': Timestamp.now(),
  });
  return db;
}

Future<void> _pump(WidgetTester tester, Widget page, FakeFirebaseFirestore db,
    {Locale locale = const Locale('en'), double textScale = 2}) async {
  tester.view.physicalSize = const Size(360, 740);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [firebaseFirestoreProvider.overrideWithValue(db)],
    child: MaterialApp(
      theme: AppTheme.light,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: page,
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  guidelines();
  final pages = <String, Widget Function()>{
    'areas': () => const AreaManagementPage(),
    'shifts': () => const ShiftTemplatePage(),
    'employees': () => const EmployeeListPage(),
    'staffing': () => const StaffingRequirementsPage(),
    'setup': () => const SetupWizardPage(),
    'responses': () => const ShiftResponsesPage(),
    'insights': () => const InsightsPage(),
    'audit': () => const AuditPage(),
  };

  for (final entry in pages.entries) {
    for (final lang in const ['en', 'ar']) {
      testWidgets('${entry.key} fits a phone with 200% text ($lang)',
          (tester) async {
        final db = await _seeded();
        await _pump(tester, entry.value(), db, locale: Locale(lang));
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('a change shows up in the history', (tester) async {
    final db = await _seeded();
    logAudit(db, 'delete', 'area', 'Pharmacy');
    await _pump(tester, const AuditPage(), db, textScale: 1);
    expect(find.text('Deleted · Area · Pharmacy'), findsOneWidget);
  });
}

// Screen-reader labels, touch-target size and text contrast at normal size.
void guidelines() {
  final pages = <String, Widget Function()>{
    'areas': () => const AreaManagementPage(),
    'shifts': () => const ShiftTemplatePage(),
    'employees': () => const EmployeeListPage(),
    'staffing': () => const StaffingRequirementsPage(),
    'setup': () => const SetupWizardPage(),
    'responses': () => const ShiftResponsesPage(),
    'insights': () => const InsightsPage(),
    'audit': () => const AuditPage(),
  };
  for (final entry in pages.entries) {
    testWidgets('${entry.key} meets screen-reader and contrast guidelines',
        (tester) async {
      final handle = tester.ensureSemantics();
      final db = await _seeded();
      await _pump(tester, entry.value(), db, textScale: 1);
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });
  }
}
