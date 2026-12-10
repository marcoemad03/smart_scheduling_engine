import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reception_workforce_scheduler/core/constants/enums.dart';
import 'package:reception_workforce_scheduler/core/providers.dart';
import 'package:reception_workforce_scheduler/core/session_providers.dart';
import 'package:reception_workforce_scheduler/core/theme/app_theme.dart';
import 'package:reception_workforce_scheduler/features/responses/presentation/shift_responses_page.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/entities/schedule_entities.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/pages/employee_weekly_schedule_page.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/providers/employee_schedule_providers.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';

Future<FakeFirebaseFirestore> _pump(WidgetTester tester, Widget page,
    {Size size = const Size(1280, 900),
    FakeFirebaseFirestore? db,
    List<Override> extra = const []}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final fake = db ?? FakeFirebaseFirestore();
  await tester.pumpWidget(ProviderScope(
    overrides: [firebaseFirestoreProvider.overrideWithValue(fake), ...extra],
    child: MaterialApp(
      theme: AppTheme.light,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: page,
    ),
  ));
  await tester.pumpAndSettle();
  return fake;
}

final _start = DateTime.now().add(const Duration(minutes: 30));

MyWeekData _week() {
  final start = _start;
  final a = ScheduleAssignment(
    id: 'as1',
    employeeId: 'e1',
    areaId: 'a1',
    startDateTime: start,
    endDateTime: start.add(const Duration(hours: 8)),
    scheduledDate: DateTime(start.year, start.month, start.day),
    status: AssignmentStatus.published,
    createdBy: 'admin',
    updatedBy: 'admin',
  );
  return MyWeekData(
    publishedSchedule: WeeklySchedule(
      id: 'w',
      weekStartDate: start,
      weekEndDate: start.add(const Duration(days: 7)),
      version: 1,
      status: ScheduleStatus.published,
      createdBy: 'admin',
      assignments: [a],
    ),
    areaNames: const {'a1': 'Emergency'},
  );
}

List<Override> _asEmployee() => [
      currentEmployeeIdProvider.overrideWithValue('e1'),
      myWeekProvider.overrideWith((ref, w) async => _week()),
    ];

void main() {
  group('Employee answers a shift', () {
    for (final size in const [Size(1280, 900), Size(360, 740)]) {
      testWidgets('confirm is saved (${size.width.toInt()}px)', (tester) async {
        final db = await _pump(tester, const EmployeeWeeklySchedulePage(),
            size: size, extra: _asEmployee());
        expect(tester.takeException(), isNull);
        await tester.tap(find.text('Confirm'));
        await tester.pumpAndSettle();
        final doc = await db.collection('shiftResponses').doc('as1_e1').get();
        expect(doc['status'], 'confirmed');
        expect(doc['employeeId'], 'e1');
        expect(find.text('Confirmed'), findsOneWidget);
      });
    }

    testWidgets('decline asks first and keeps the reason', (tester) async {
      final db = await _pump(tester, const EmployeeWeeklySchedulePage(),
          extra: _asEmployee());
      await tester.tap(find.text('Decline'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Family event');
      await tester.tap(find.widgetWithText(FilledButton, 'Decline'));
      await tester.pumpAndSettle();
      final doc = await db.collection('shiftResponses').doc('as1_e1').get();
      expect(doc['status'], 'declined');
      expect(doc['note'], 'Family event');
    });

    testWidgets('cancelling the decline dialog saves nothing', (tester) async {
      final db = await _pump(tester, const EmployeeWeeklySchedulePage(),
          extra: _asEmployee());
      await tester.tap(find.text('Decline'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect((await db.collection('shiftResponses').get()).docs, isEmpty);
    });

    testWidgets('an answer can be changed', (tester) async {
      final db = await _pump(tester, const EmployeeWeeklySchedulePage(),
          extra: _asEmployee());
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Change'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Decline'));
      await tester.pumpAndSettle();
      final doc = await db.collection('shiftResponses').doc('as1_e1').get();
      expect(doc['status'], 'declined');
    });
  });

  testWidgets('a moved shift asks again', (tester) async {
    final db = FakeFirebaseFirestore();
    await db.collection('shiftResponses').doc('as1_e1').set({
      'assignmentId': 'as1',
      'employeeId': 'e1',
      'status': 'confirmed',
      'respondedAt': Timestamp.now(),
      'shiftStart':
          Timestamp.fromDate(_start.subtract(const Duration(hours: 3))),
    });
    await _pump(tester, const EmployeeWeeklySchedulePage(),
        db: db, extra: _asEmployee());
    expect(find.text('Confirm'), findsOneWidget);
  });

  group('Manager sees the answers', () {
    testWidgets('declined shifts are listed with the reason', (tester) async {
      final db = FakeFirebaseFirestore();
      await db.collection('employees').doc('e1').set({
        'employeeId': 'e1',
        'firstName': 'Mona',
        'lastName': 'Ali',
        'email': 'm@x.com',
        'phone': '',
        'employeeCode': '0001',
        'hireDate': Timestamp.now(),
        'maxWeeklyHours': 40,
        'isActive': true,
      });
      await db.collection('shiftResponses').doc('as1').set({
        'assignmentId': 'as1',
        'employeeId': 'e1',
        'status': 'declined',
        'note': 'Family event',
        'respondedAt': Timestamp.now(),
        'shiftStart': Timestamp.fromDate(DateTime(2027, 1, 4, 7)),
      });
      await db.collection('shiftResponses').doc('as2').set({
        'assignmentId': 'as2',
        'employeeId': 'e1',
        'status': 'confirmed',
        'note': '',
        'respondedAt': Timestamp.now(),
      });
      await _pump(tester, const ShiftResponsesPage(), db: db);
      expect(find.textContaining('Mona Ali'), findsOneWidget);
      expect(find.textContaining('Family event'), findsOneWidget);
      expect(find.textContaining('Shift: Mon, Jan 4'), findsOneWidget);
      await tester.tap(find.text('All answers'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Mona Ali'), findsNWidgets(2));
    });

    testWidgets('empty state when nobody declined', (tester) async {
      await _pump(tester, const ShiftResponsesPage());
      expect(find.text('Nobody has declined a shift'), findsOneWidget);
    });
  });
}
