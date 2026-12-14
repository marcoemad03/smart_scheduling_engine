import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reception_workforce_scheduler/core/constants/enums.dart';
import 'package:reception_workforce_scheduler/core/providers.dart';
import 'package:reception_workforce_scheduler/core/theme/app_theme.dart';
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
      myWeekProvider.overrideWith((ref, w) => Stream.value(_week())),
    ];

void main() {
  group('F21: a published shift needs no confirmation', () {
    for (final size in const [Size(1280, 900), Size(360, 740)]) {
      testWidgets('no confirm / decline buttons (${size.width.toInt()}px)',
          (tester) async {
        final db = await _pump(tester, const EmployeeWeeklySchedulePage(),
            size: size, extra: _asEmployee());
        expect(tester.takeException(), isNull);
        expect(find.text('Confirm'), findsNothing);
        expect(find.text('Decline'), findsNothing);
        expect(find.text('Emergency • Morning • 8 h', findRichText: true),
            findsNothing,
            reason: 'units are localized, no raw "8h"');
        expect(find.textContaining('8 h'), findsOneWidget);
        expect((await db.collection('shiftResponses').get()).docs, isEmpty);
      });
    }

    testWidgets("“can't come” offers a day off or a swap", (tester) async {
      await _pump(tester, const EmployeeWeeklySchedulePage(),
          extra: _asEmployee());
      await tester.tap(find.text("Can't come?"));
      await tester.pumpAndSettle();
      expect(find.text('Ask for a day off'), findsOneWidget);
      expect(find.text('Ask to swap with a colleague'), findsOneWidget);
    });
  });
}
