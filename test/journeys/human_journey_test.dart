// "Act like a person" journeys: drive the real admin pages with an in-memory
// Firestore and check what a user would expect to happen. A failing test here
// is a real defect, not a missing feature.
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reception_workforce_scheduler/core/providers.dart';
import 'package:reception_workforce_scheduler/core/theme/app_theme.dart';
import 'package:reception_workforce_scheduler/features/areas/presentation/pages/area_management_page.dart';
import 'package:reception_workforce_scheduler/features/employees/presentation/pages/employee_list_page.dart';
import 'package:reception_workforce_scheduler/features/setup/presentation/setup_wizard_page.dart';
import 'package:reception_workforce_scheduler/features/shifts/presentation/pages/shift_template_page.dart';
import 'package:reception_workforce_scheduler/features/staffing/presentation/pages/staffing_requirements_page.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';

Future<FakeFirebaseFirestore> _pump(
  WidgetTester tester,
  Widget page, {
  Size size = const Size(1280, 900),
  Locale locale = const Locale('en'),
  FakeFirebaseFirestore? db,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final fake = db ?? FakeFirebaseFirestore();
  await tester.pumpWidget(ProviderScope(
    overrides: [firebaseFirestoreProvider.overrideWithValue(fake)],
    child: MaterialApp(
      theme: AppTheme.light,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: page,
    ),
  ));
  await tester.pumpAndSettle();
  return fake;
}

Future<void> _seedArea(FakeFirebaseFirestore db, String id, String name,
    {int order = 1}) async {
  await db.collection('areas').doc(id).set({
    'areaId': id,
    'name': name,
    'description': '',
    'orderIndex': order,
    'isActive': true,
  });
}

Future<void> _seedTemplate(FakeFirebaseFirestore db, String id, String name,
    {int start = 480, int duration = 480}) async {
  await db.collection('shiftTemplates').doc(id).set({
    'templateId': id,
    'name': name,
    'startMinute': start,
    'durationMinutes': duration,
    'isNightShift': false,
    'colorValue': 0xFF2196F3,
    'isActive': true,
    'createdAt': Timestamp.now(),
  });
}

Future<void> _seedEmployee(FakeFirebaseFirestore db, String id, String first,
    {String email = '', String phone = '', String code = ''}) async {
  await db.collection('employees').doc(id).set({
    'employeeId': id,
    'firstName': first,
    'lastName': 'Tester',
    'email': email.isEmpty ? '$id@x.com' : email,
    'phone': phone,
    'employeeCode': code,
    'hireDate': Timestamp.now(),
    'maxWeeklyHours': 48,
    'isActive': true,
    'createdAt': Timestamp.now(),
  });
}

/// Opens the ⋮ menu of the first card and taps [item].
Future<void> _menu(WidgetTester tester, String item) async {
  await tester.tap(find.byType(PopupMenuButton<String>).first);
  await tester.pumpAndSettle();
  await tester.tap(find.text(item).last);
  await tester.pumpAndSettle();
}

Future<void> _save(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Save'));
  await tester.tap(find.text('Save'));
  await tester.pumpAndSettle();
}

void main() {
  group('Areas', () {
    testWidgets('saving with an empty name tells the user what is wrong',
        (tester) async {
      await _pump(tester, const AreaManagementPage());
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      await _save(tester);
      expect(find.byType(Form), findsOneWidget);
      expect(find.text('Required'), findsOneWidget);
    });

    testWidgets('a new area is saved and listed', (tester) async {
      final db = await _pump(tester, const AreaManagementPage());
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).first, 'Emergency');
      await _save(tester);
      expect(find.text('Emergency'), findsOneWidget);
      expect((await db.collection('areas').get()).docs, hasLength(1));
    });

    testWidgets('two areas never share a display order', (tester) async {
      final db = await _pump(tester, const AreaManagementPage());
      for (final n in ['A', 'B']) {
        await tester.tap(find.byType(FloatingActionButton));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextFormField).first, n);
        await _save(tester);
      }
      final orders = (await db.collection('areas').get())
          .docs
          .map((d) => d['orderIndex'])
          .toSet();
      expect(orders, hasLength(2));
    });

    testWidgets('the same area name cannot be added twice', (tester) async {
      final db = FakeFirebaseFirestore();
      await _seedArea(db, 'a1', 'Emergency');
      await _pump(tester, const AreaManagementPage(), db: db);
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).first, ' emergency ');
      await _save(tester);
      expect((await db.collection('areas').get()).docs, hasLength(1));
      expect(find.textContaining('already one named'), findsOneWidget);
    });

    testWidgets('delete then Cancel keeps the area and does not crash',
        (tester) async {
      final db = FakeFirebaseFirestore();
      await _seedArea(db, 'a1', 'Emergency');
      await _pump(tester, const AreaManagementPage(), db: db);
      await _menu(tester, 'Delete');
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect((await db.collection('areas').get()).docs, hasLength(1));
      expect(find.text('Emergency'), findsOneWidget);
    });

    testWidgets('an unused area is deleted after confirmation', (tester) async {
      final db = FakeFirebaseFirestore();
      await _seedArea(db, 'a1', 'Emergency');
      await _pump(tester, const AreaManagementPage(), db: db);
      await _menu(tester, 'Delete');
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();
      expect((await db.collection('areas').get()).docs, isEmpty);
    });

    testWidgets('an area in use explains where and offers to deactivate',
        (tester) async {
      final db = FakeFirebaseFirestore();
      await _seedArea(db, 'a1', 'Emergency');
      await db.collection('staffingRequirements').doc('r1').set({
        'requirementId': 'r1',
        'areaId': 'a1',
        'dayOfWeek': 1,
        'shiftTemplateId': 't',
        'requiredCount': 2,
      });
      await _pump(tester, const AreaManagementPage(), db: db);
      await _menu(tester, 'Delete');
      expect(find.textContaining('1 staffing rules'), findsOneWidget);
      await tester.tap(find.text('Deactivate instead'));
      await tester.pumpAndSettle();
      final doc = await db.collection('areas').doc('a1').get();
      expect(doc['isActive'], false);
      expect((await db.collection('areas').get()).docs, hasLength(1));
    });

    testWidgets('empty list invites the first area', (tester) async {
      await _pump(tester, const AreaManagementPage());
      expect(find.text('No areas defined yet'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Add Area'), findsOneWidget);
    });

    testWidgets('form fits a phone', (tester) async {
      await _pump(tester, const AreaManagementPage(),
          size: const Size(360, 700));
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  group('Shift templates', () {
    testWidgets('a 7.5 hour template can be opened for editing',
        (tester) async {
      final db = FakeFirebaseFirestore();
      await _seedTemplate(db, 't1', 'Split', duration: 450);
      await _pump(tester, const ShiftTemplatePage(), db: db);
      await tester.tap(find.text('Split'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('7.5 h'), findsWidgets);
    });

    testWidgets('16:00 for 8h is not described as overnight', (tester) async {
      final db = FakeFirebaseFirestore();
      await _seedTemplate(db, 't1', 'Evening', start: 960);
      await _pump(tester, const ShiftTemplatePage(), db: db);
      expect(find.textContaining('+1 day'), findsNothing);
      await tester.tap(find.text('Evening'));
      await tester.pumpAndSettle();
      expect(find.text('Overnight shift'), findsNothing);
    });

    testWidgets('an overnight template is labelled as such', (tester) async {
      final db = FakeFirebaseFirestore();
      await _seedTemplate(db, 't1', 'Night', start: 1380);
      await _pump(tester, const ShiftTemplatePage(), db: db);
      expect(find.textContaining('+1 day'), findsOneWidget);
    });

    testWidgets('quick start fills the name and times, then saves',
        (tester) async {
      final db = await _pump(tester, const ShiftTemplatePage());
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Night 23:00'));
      await tester.pumpAndSettle();
      expect(find.text('Overnight shift'), findsOneWidget);
      await _save(tester);
      final docs = (await db.collection('shiftTemplates').get()).docs;
      expect(docs, hasLength(1));
      expect(docs.single['name'], 'Night');
      expect(docs.single['startMinute'], 1380);
      expect(docs.single['durationMinutes'], 480);
      expect(docs.single['isNightShift'], true);
    });

    testWidgets('two templates with the same name are refused', (tester) async {
      final db = FakeFirebaseFirestore();
      await _seedTemplate(db, 't1', 'Morning');
      await _pump(tester, const ShiftTemplatePage(), db: db);
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).first, 'morning');
      await _save(tester);
      expect((await db.collection('shiftTemplates').get()).docs, hasLength(1));
    });

    testWidgets('dialog fits a phone', (tester) async {
      await _pump(tester, const ShiftTemplatePage(),
          size: const Size(360, 700));
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('a template used by staffing rules warns before delete',
        (tester) async {
      final db = FakeFirebaseFirestore();
      await _seedTemplate(db, 't1', 'Morning');
      await db.collection('staffingRequirements').doc('r1').set({
        'requirementId': 'r1',
        'areaId': 'a1',
        'dayOfWeek': 1,
        'shiftTemplateId': 't1',
        'requiredCount': 2,
      });
      await _pump(tester, const ShiftTemplatePage(), db: db);
      await _menu(tester, 'Delete');
      expect(find.textContaining('staffing rules'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect((await db.collection('shiftTemplates').get()).docs, hasLength(1));
    });
  });

  group('Employees', () {
    Future<void> openCreate(WidgetTester tester) async {
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
    }

    Future<void> fillBasics(WidgetTester tester,
        {String first = 'Mona', String email = 'mona@x.com'}) async {
      final f = find.byType(TextFormField);
      await tester.enterText(f.at(0), first);
      await tester.enterText(f.at(1), 'Ali');
      await tester.enterText(f.at(3), email);
    }

    Future<void> accountOff(WidgetTester tester) async {
      final sw = find.widgetWithText(SwitchListTile, 'Create login account');
      await tester.ensureVisible(sw);
      await tester.tap(sw);
      await tester.pumpAndSettle();
    }

    testWidgets('empty state invites the first employee', (tester) async {
      await _pump(tester, const EmployeeListPage());
      expect(find.widgetWithText(FilledButton, 'Add Employee'), findsOneWidget);
    });

    testWidgets('create form fits a phone', (tester) async {
      await _pump(tester, const EmployeeListPage(), size: const Size(360, 740));
      await openCreate(tester);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the list fits a phone and a laptop without scrolling sideways',
        (tester) async {
      for (final size in const [Size(360, 740), Size(1280, 800)]) {
        final db = FakeFirebaseFirestore();
        await _seedEmployee(db, 'e1', 'Mona', phone: '01001234567');
        await _pump(tester, const EmployeeListPage(), size: size, db: db);
        expect(tester.takeException(), isNull);
        // Every card action is reachable on screen.
        final menu =
            tester.getCenter(find.byType(PopupMenuButton<String>).first);
        expect(menu.dx, lessThan(size.width));
      }
    });

    testWidgets('a new employee gets the next free code', (tester) async {
      final db = FakeFirebaseFirestore();
      await _seedEmployee(db, 'e1', 'Mona', code: '0007');
      await _pump(tester, const EmployeeListPage(), db: db);
      await openCreate(tester);
      expect(find.widgetWithText(TextFormField, '0008'), findsOneWidget);
    });

    testWidgets('a malformed phone number is rejected', (tester) async {
      await _pump(tester, const EmployeeListPage());
      await openCreate(tester);
      await fillBasics(tester);
      await accountOff(tester);
      await tester.enterText(find.byType(TextFormField).at(4), 'abc');
      await _save(tester);
      expect(find.textContaining('valid mobile number'), findsOneWidget);
    });

    testWidgets('weekly hours must be a sensible number', (tester) async {
      final db = await _pump(tester, const EmployeeListPage());
      await openCreate(tester);
      await fillBasics(tester);
      await accountOff(tester);
      await tester.enterText(find.byType(TextFormField).at(5), '-5');
      await _save(tester);
      expect(find.textContaining('between 1 and 80'), findsOneWidget);
      expect((await db.collection('employees').get()).docs, isEmpty);
    });

    testWidgets('an employee can be created without a login account',
        (tester) async {
      final db = await _pump(tester, const EmployeeListPage());
      await openCreate(tester);
      await fillBasics(tester);
      await tester.enterText(find.byType(TextFormField).at(4), '01001234567');
      await accountOff(tester);
      await _save(tester);
      final docs = (await db.collection('employees').get()).docs;
      expect(docs, hasLength(1));
      expect(docs.single['firstName'], 'Mona');
      expect(docs.single['phone'], '01001234567');
      expect(docs.single['maxWeeklyHours'], 48);
      expect(find.text('Mona Ali'), findsOneWidget);
    });

    testWidgets('the same email cannot be used for two employees',
        (tester) async {
      final db = FakeFirebaseFirestore();
      await _seedEmployee(db, 'e1', 'Mona', email: 'mona@x.com');
      await _pump(tester, const EmployeeListPage(), db: db);
      await openCreate(tester);
      await fillBasics(tester, first: 'Other', email: 'MONA@x.com');
      await accountOff(tester);
      await _save(tester);
      expect((await db.collection('employees').get()).docs, hasLength(1));
      expect(find.textContaining('already belongs to Mona'), findsOneWidget);
    });

    testWidgets('cancelling the form changes nothing in the database',
        (tester) async {
      final db = FakeFirebaseFirestore();
      await _seedArea(db, 'a1', 'ER');
      await _seedEmployee(db, 'e1', 'Mona');
      await _pump(tester, const EmployeeListPage(), db: db);
      await _menu(tester, 'Edit');
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      final doc = await db.collection('employees').doc('e1').get();
      expect(
          doc.data()!.containsKey('preferredAreaIds') == false ||
              (doc['preferredAreaIds'] as List).isEmpty,
          true);
    });

    testWidgets('deleting an employee also removes their scheduled shifts',
        (tester) async {
      final db = FakeFirebaseFirestore();
      await _seedEmployee(db, 'e1', 'Mona');
      await _seedEmployee(db, 'e2', 'Omar');
      await db.collection('weeklySchedules').doc('w1').set({
        'assignments': [
          {'id': 's1', 'employeeId': 'e1', 'areaId': 'a'},
          {'id': 's2', 'employeeId': 'e2', 'areaId': 'a'},
        ],
      });
      await _pump(tester, const EmployeeListPage(), db: db);
      // Mona sorts first.
      await _menu(tester, 'Delete');
      expect(find.textContaining('1 scheduled shifts'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();
      expect((await db.collection('employees').get()).docs, hasLength(1));
      final left = (await db
          .collection('weeklySchedules')
          .doc('w1')
          .get())['assignments'] as List;
      expect(left, hasLength(1));
      expect(left.single['employeeId'], 'e2');
    });

    testWidgets('search that matches nobody offers to clear the filter',
        (tester) async {
      final db = FakeFirebaseFirestore();
      await _seedEmployee(db, 'e1', 'Mona');
      await _pump(tester, const EmployeeListPage(), db: db);
      await tester.enterText(find.byType(SearchBar), 'zzz');
      await tester.pumpAndSettle();
      expect(find.text('Clear filters'), findsOneWidget);
    });
  });

  group('Staffing planner', () {
    Future<FakeFirebaseFirestore> seeded(WidgetTester tester,
        {Size size = const Size(1280, 1000),
        Locale? locale,
        bool team = false}) async {
      final db = FakeFirebaseFirestore();
      await _seedArea(db, 'a1', 'Emergency');
      await _seedArea(db, 'a2', 'Pharmacy', order: 2);
      await _seedTemplate(db, 't1', 'Morning');
      await _seedTemplate(db, 't2', 'Evening', start: 900);
      if (team) {
        for (var i = 0; i < 3; i++) {
          await _seedEmployee(db, 'e$i', 'E$i');
        }
      }
      await _pump(tester, const StaffingRequirementsPage(),
          db: db, size: size, locale: locale ?? const Locale('en'));
      return db;
    }

    Finder cell(String shift, String day, int n) =>
        find.bySemanticsLabel('Emergency, $shift, $day: $n people');

    testWidgets('without areas or shifts it explains what to do first',
        (tester) async {
      await _pump(tester, const StaffingRequirementsPage());
      expect(find.textContaining('at least one area and one shift'),
          findsOneWidget);
    });

    testWidgets('select cells, set a number, save: one rule per day',
        (tester) async {
      final db = await seeded(tester);
      await tester.tap(cell('Morning', 'Monday', 0));
      await tester.tap(cell('Morning', 'Tuesday', 0));
      await tester.pumpAndSettle();
      expect(find.text('2 selected'), findsOneWidget);
      await tester.tap(find.widgetWithText(ChoiceChip, '3'));
      await tester.pumpAndSettle();
      expect(find.text('2 unsaved changes'), findsOneWidget);
      await tester.tap(find.text('Save changes'));
      await tester.pumpAndSettle();
      final docs = (await db.collection('staffingRequirements').get()).docs;
      expect(docs, hasLength(2));
      expect(docs.map((d) => d['dayOfWeek']).toSet(), {1, 2});
      expect(docs.every((d) => d['requiredCount'] == 3), isTrue);
      expect(find.textContaining('unsaved'), findsNothing);
    });

    testWidgets('tapping a shift name selects its whole week', (tester) async {
      final db = await seeded(tester);
      await tester.tap(find.text('Morning').first);
      await tester.pumpAndSettle();
      expect(find.text('7 selected'), findsOneWidget);
      await tester.tap(find.widgetWithText(ChoiceChip, '2'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save changes'));
      await tester.pumpAndSettle();
      // Seven equal days collapse into a single every-day rule.
      final docs = (await db.collection('staffingRequirements').get()).docs;
      expect(docs, hasLength(1));
      expect(docs.single['dayOfWeek'], 0);
      expect(docs.single['requiredCount'], 2);
    });

    testWidgets('changing one day of an every-day rule splits it correctly',
        (tester) async {
      final db = FakeFirebaseFirestore();
      await _seedArea(db, 'a1', 'Emergency');
      await _seedTemplate(db, 't1', 'Morning');
      await db.collection('staffingRequirements').doc('old').set({
        'requirementId': 'old',
        'areaId': 'a1',
        'dayOfWeek': 0,
        'shiftTemplateId': 't1',
        'requiredCount': 2,
      });
      await _pump(tester, const StaffingRequirementsPage(),
          db: db, size: const Size(1280, 1000));
      await tester.tap(cell('Morning', 'Friday', 2));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, '0'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save changes'));
      await tester.pumpAndSettle();
      final docs = (await db.collection('staffingRequirements').get()).docs;
      expect(docs.any((d) => d.id == 'old'), isFalse);
      expect(docs, hasLength(6));
      expect(docs.any((d) => d['dayOfWeek'] == 5), isFalse);
      expect(docs.every((d) => d['requiredCount'] == 2), isTrue);
    });

    testWidgets('discard throws the edits away without touching the database',
        (tester) async {
      final db = await seeded(tester);
      await tester.tap(cell('Morning', 'Monday', 0));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, '4'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      expect(find.textContaining('unsaved'), findsNothing);
      expect((await db.collection('staffingRequirements').get()).docs, isEmpty);
    });

    testWidgets('the capacity bar warns when the team cannot cover the plan',
        (tester) async {
      await seeded(tester, team: true);
      expect(find.textContaining('Your team can cover'), findsOneWidget);
      await tester.tap(find.text('Morning').first);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, '5'));
      await tester.pumpAndSettle();
      // 5 people x 8h x 7 days = 280h vs 3 x 48h = 144h.
      expect(find.textContaining('Short by 136'), findsOneWidget);
    });

    testWidgets('the hospital preset fills only empty cells', (tester) async {
      final db = await seeded(tester);
      await tester.tap(find.text('Fill empty cells from the hospital preset'));
      await tester.pumpAndSettle();
      expect(find.text('2 selected'), findsNothing);
      expect(find.textContaining('unsaved'), findsOneWidget);
      await tester.tap(find.text('Save changes'));
      await tester.pumpAndSettle();
      // Emergency: morning 2 + evening 2, every day.
      final docs = (await db.collection('staffingRequirements').get()).docs;
      expect(docs, hasLength(2));
      expect(docs.every((d) => d['dayOfWeek'] == 0 && d['requiredCount'] == 2),
          isTrue);
    });

    testWidgets('patterns: copy one day to all others', (tester) async {
      final db = FakeFirebaseFirestore();
      await _seedArea(db, 'a1', 'Emergency');
      await _seedTemplate(db, 't1', 'Morning');
      await db.collection('staffingRequirements').doc('m').set({
        'requirementId': 'm',
        'areaId': 'a1',
        'dayOfWeek': 1,
        'shiftTemplateId': 't1',
        'requiredCount': 4,
      });
      await _pump(tester, const StaffingRequirementsPage(),
          db: db, size: const Size(1280, 1000));
      await tester.tap(find.text('Patterns'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('All other days'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save changes'));
      await tester.pumpAndSettle();
      final docs = (await db.collection('staffingRequirements').get()).docs;
      expect(docs, hasLength(1));
      expect(docs.single['dayOfWeek'], 0);
      expect(docs.single['requiredCount'], 4);
    });

    testWidgets('patterns: remove 1 from chosen days never goes below 0',
        (tester) async {
      final db = FakeFirebaseFirestore();
      await _seedArea(db, 'a1', 'Emergency');
      await _seedTemplate(db, 't1', 'Morning');
      await db.collection('staffingRequirements').doc('m').set({
        'requirementId': 'm',
        'areaId': 'a1',
        'dayOfWeek': 0,
        'shiftTemplateId': 't1',
        'requiredCount': 1,
      });
      await _pump(tester, const StaffingRequirementsPage(),
          db: db, size: const Size(1280, 1000));
      await tester.tap(find.text('Patterns'));
      await tester.pumpAndSettle();
      // Second chip group (adjust): pick Friday and Saturday.
      await tester.tap(find.widgetWithText(FilterChip, 'Friday').last);
      await tester.tap(find.widgetWithText(FilterChip, 'Saturday').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove 1'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save changes'));
      await tester.pumpAndSettle();
      final docs = (await db.collection('staffingRequirements').get()).docs;
      expect(docs.map((d) => d['dayOfWeek']).toSet(), {1, 2, 3, 4, 7});
      expect(docs.every((d) => d['requiredCount'] == 1), isTrue);
    });

    testWidgets('a saved pattern can be applied to another area',
        (tester) async {
      final db = FakeFirebaseFirestore();
      await _seedArea(db, 'a1', 'Emergency');
      await _seedArea(db, 'a2', 'Pharmacy', order: 2);
      await _seedTemplate(db, 't1', 'Morning');
      await db.collection('staffingRequirements').doc('m').set({
        'requirementId': 'm',
        'areaId': 'a1',
        'dayOfWeek': 5,
        'shiftTemplateId': 't1',
        'requiredCount': 3,
      });
      await _pump(tester, const StaffingRequirementsPage(),
          db: db, size: const Size(1280, 1000));

      // Save Emergency's week as "Eid".
      await tester.tap(find.text('Saved patterns'));
      await tester.pumpAndSettle();
      expect(find.text('No saved patterns yet.'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Eid');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save this week'));
      await tester.pumpAndSettle();
      final saved = (await db.collection('staffingPatterns').get()).docs;
      expect(saved.single['name'], 'Eid');

      // Apply it to Pharmacy and save.
      await tester.tap(find.textContaining('Pharmacy'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Saved patterns'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Eid'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save changes'));
      await tester.pumpAndSettle();
      final pharmacy = (await db
              .collection('staffingRequirements')
              .where('areaId', isEqualTo: 'a2')
              .get())
          .docs;
      expect(pharmacy.single['dayOfWeek'], 5);
      expect(pharmacy.single['requiredCount'], 3);
      expect(tester.takeException(), isNull);
    });

    testWidgets('another area can be copied in as a draft', (tester) async {
      final db = FakeFirebaseFirestore();
      await _seedArea(db, 'a1', 'Emergency');
      await _seedArea(db, 'a2', 'Pharmacy', order: 2);
      await _seedTemplate(db, 't1', 'Morning');
      await db.collection('staffingRequirements').doc('r').set({
        'requirementId': 'r',
        'areaId': 'a2',
        'dayOfWeek': 0,
        'shiftTemplateId': 't1',
        'requiredCount': 3,
      });
      await _pump(tester, const StaffingRequirementsPage(),
          db: db, size: const Size(1280, 1000));
      await tester.tap(find.text('Copy from another area'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pharmacy').last);
      await tester.pumpAndSettle();
      expect(find.textContaining('unsaved'), findsOneWidget);
      expect((await db.collection('staffingRequirements').get()).docs,
          hasLength(1));
    });

    testWidgets('a rule whose shift was deleted is listed for cleanup',
        (tester) async {
      final db = FakeFirebaseFirestore();
      await _seedArea(db, 'a1', 'Emergency');
      await _seedTemplate(db, 't1', 'Morning');
      await db.collection('staffingRequirements').doc('r1').set({
        'requirementId': 'r1',
        'areaId': 'a1',
        'dayOfWeek': 1,
        'shiftTemplateId': 'gone',
        'requiredCount': 2,
      });
      await _pump(tester, const StaffingRequirementsPage(),
          db: db, size: const Size(1280, 1000));
      expect(find.text('Rules to clean up'), findsOneWidget);
      await tester.ensureVisible(find.byIcon(Icons.delete_outline));
      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pumpAndSettle();
      expect((await db.collection('staffingRequirements').get()).docs, isEmpty);
    });

    testWidgets('fits a phone in both languages', (tester) async {
      await seeded(tester, size: const Size(360, 740));
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Morning').first);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await seeded(tester,
          size: const Size(360, 740), locale: const Locale('ar'));
      expect(tester.takeException(), isNull);
    });
  });

  group('Guided setup', () {
    Future<void> next(WidgetTester tester,
        [String label = 'Save and continue']) async {
      final f = find.text(label);
      await tester.ensureVisible(f);
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    testWidgets('an empty hospital is set up in a few taps', (tester) async {
      final db = await _pump(tester, const SetupWizardPage(),
          size: const Size(1280, 1000));
      await next(tester); // areas (starter pack preselected)
      expect((await db.collection('areas').get()).docs, hasLength(4));
      await next(tester); // shifts
      final shifts = (await db.collection('shiftTemplates').get()).docs;
      expect(shifts, hasLength(3));
      expect(
          shifts.any((d) => d['name'] == 'Night' && d['isNightShift'] == true),
          isTrue);
      await next(tester); // headcount
      final rules = (await db.collection('staffingRequirements').get()).docs;
      expect(rules, isNotEmpty);
      expect(rules.every((d) => d['dayOfWeek'] == 0), isTrue);
      await next(tester, 'Skip'); // team
      expect(find.text('Your setup is ready'), findsOneWidget);
    });

    testWidgets('running it twice never duplicates anything', (tester) async {
      final db = await _pump(tester, const SetupWizardPage(),
          size: const Size(1280, 1000));
      await next(tester);
      await next(tester);
      await next(tester);
      await next(tester, 'Skip');
      // Second run on the same data (fresh widget tree).
      await tester.pumpWidget(const SizedBox());
      await _pump(tester, const SetupWizardPage(),
          size: const Size(1280, 1000), db: db);
      await next(tester);
      await next(tester);
      await next(tester);
      expect((await db.collection('areas').get()).docs, hasLength(4));
      expect((await db.collection('shiftTemplates').get()).docs, hasLength(3));
    });

    testWidgets('pasted employees are previewed and imported', (tester) async {
      final db = FakeFirebaseFirestore();
      await _seedArea(db, 'a1', 'Emergency');
      await _seedTemplate(db, 't1', 'Morning');
      await _pump(tester, const SetupWizardPage(),
          size: const Size(1280, 1000), db: db);
      await next(tester);
      await next(tester);
      await next(tester);
      await tester.enterText(find.byType(TextField).first,
          'Mona Ali, 01001234567, mona@x.com, 40\nbad line, , not-mail');
      await tester.pumpAndSettle();
      expect(find.textContaining('Email is not valid'), findsOneWidget);
      await next(tester);
      final emps = (await db.collection('employees').get()).docs;
      expect(emps, hasLength(1));
      expect(emps.single['firstName'], 'Mona');
      expect(emps.single['employeeCode'], '0001');
    });

    testWidgets('fits a phone in Arabic', (tester) async {
      await _pump(tester, const SetupWizardPage(),
          size: const Size(360, 740), locale: const Locale('ar'));
      expect(tester.takeException(), isNull);
    });
  });
}
