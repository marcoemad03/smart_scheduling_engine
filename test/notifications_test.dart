import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reception_workforce_scheduler/core/constants/enums.dart';
import 'package:reception_workforce_scheduler/core/providers.dart';
import 'package:reception_workforce_scheduler/core/session_providers.dart';
import 'package:reception_workforce_scheduler/core/theme/app_theme.dart';
import 'package:reception_workforce_scheduler/features/notifications/data/notify.dart';
import 'package:reception_workforce_scheduler/features/notifications/presentation/pages/notifications_page.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/entities/schedule_entities.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';

ScheduleAssignment _a(String id, String who, int hour) {
  final start = DateTime(2027, 1, 4, hour);
  return ScheduleAssignment(
    id: id,
    employeeId: who,
    areaId: 'a1',
    startDateTime: start,
    endDateTime: start.add(const Duration(hours: 8)),
    scheduledDate: DateTime(2027, 1, 4),
    status: AssignmentStatus.published,
    createdBy: 'x',
    updatedBy: 'x',
  );
}

WeeklySchedule _week(List<ScheduleAssignment> a) => WeeklySchedule(
      id: '2027-1-4',
      weekStartDate: DateTime(2027, 1, 4),
      weekEndDate: DateTime(2027, 1, 10),
      version: 1,
      status: ScheduleStatus.published,
      createdBy: 'x',
      assignments: a,
    );

Future<Map<String, Map<String, dynamic>>> _all(
        FakeFirebaseFirestore db) async =>
    {
      for (final d in (await db.collection('notifications').get()).docs)
        d['userId'] as String: d.data()
    };

void main() {
  group('Publishing tells each employee once', () {
    test('first publish notifies everyone with shifts', () async {
      final db = FakeFirebaseFirestore();
      await notifySchedulePublished(db,
          _week([_a('1', 'mona', 8), _a('2', 'mona', 16), _a('3', 'ali', 8)]));
      final n = await _all(db);
      expect(n.keys, unorderedEquals(['mona', 'ali']));
      expect(n['mona']!['shifts'], 2);
      expect(n['mona']!['type'], 'schedule_published');
    });

    test('publishing again without changes stays quiet', () async {
      final db = FakeFirebaseFirestore();
      final week = _week([_a('1', 'mona', 8)]);
      await notifySchedulePublished(db, week);
      final doc = (await db.collection('notifications').get()).docs.single;
      await doc.reference.update({'isRead': true});
      await notifySchedulePublished(db, week);
      final again = (await db.collection('notifications').get()).docs;
      expect(again, hasLength(1));
      expect(again.single['isRead'], isTrue);
    });

    test('a moved shift and a removed person are both told', () async {
      final db = FakeFirebaseFirestore();
      await notifySchedulePublished(
          db, _week([_a('1', 'mona', 8), _a('2', 'ali', 8)]));
      await notifySchedulePublished(db, _week([_a('1', 'mona', 10)]));
      final n = await _all(db);
      expect(n['mona']!['type'], 'schedule_changed');
      expect(n['mona']!['isRead'], isFalse);
      expect(n['ali']!['shifts'], 0);
    });
  });

  test('a leave decision reaches the employee', () async {
    final db = FakeFirebaseFirestore();
    await db.collection('leaveRequests').doc('l1').set({
      'employeeId': 'mona',
      'startDateTime': Timestamp.fromDate(DateTime(2027, 2, 1)),
      'endDateTime': Timestamp.fromDate(DateTime(2027, 2, 3)),
    });
    notifyLeaveDecision(db, 'l1', true);
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
    final n = await _all(db);
    expect(n['mona']!['type'], 'leave_approved');
  });

  testWidgets('the employee reads it in their own language', (tester) async {
    final db = FakeFirebaseFirestore();
    await notifySchedulePublished(
        db, _week([_a('1', 'mona', 8), _a('2', 'mona', 16)]));
    await tester.pumpWidget(ProviderScope(
      overrides: [
        firebaseFirestoreProvider.overrideWithValue(db),
        currentEmployeeIdProvider.overrideWithValue('mona'),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('ar'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: const NotificationsPage(),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text('جدولك صدر'), findsOneWidget);
    expect(find.textContaining('ورديتان'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
