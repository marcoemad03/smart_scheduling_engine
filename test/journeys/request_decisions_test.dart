import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reception_workforce_scheduler/core/providers.dart';
import 'package:reception_workforce_scheduler/core/session_providers.dart';
import 'package:reception_workforce_scheduler/core/theme/app_theme.dart';
import 'package:reception_workforce_scheduler/features/leaves/presentation/pages/admin_leave_requests_page.dart';
import 'package:reception_workforce_scheduler/features/swaps/presentation/pages/admin_swap_requests_page.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';

// F28: approve / reject are labelled buttons, and rejecting asks for a note.

Future<void> _pump(WidgetTester tester, Widget page, FakeFirebaseFirestore db,
    Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      firebaseFirestoreProvider.overrideWithValue(db),
      currentUidProvider.overrideWithValue('boss'),
    ],
    child: MaterialApp(
      theme: AppTheme.light,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: page,
    ),
  ));
  await tester.pumpAndSettle();
}

Future<FakeFirebaseFirestore> _db() async {
  final db = FakeFirebaseFirestore();
  final when = Timestamp.fromDate(DateTime(2030, 1, 8, 8));
  await db.collection('swapRequests').doc('s1').set({
    'swapId': 's1',
    'requestingEmployeeId': 'sara',
    'targetEmployeeId': '',
    'assignmentId': 'a1',
    'preferredDatetime': when,
    'status': 'pending',
    'notes': 'family thing',
    'createdAt': when,
  });
  await db.collection('leaveRequests').doc('l1').set({
    'requestId': 'l1',
    'employeeId': 'sara',
    'type': 'vacation',
    'startDateTime': when,
    'endDateTime': when,
    'status': 'pending',
    'notes': '',
    'createdAt': when,
  });
  return db;
}

void main() {
  for (final size in const [Size(1280, 900), Size(360, 740)]) {
    final w = size.width.toInt();

    testWidgets('swap: labelled buttons and reject with a note (${w}px)',
        (tester) async {
      final db = await _db();
      await _pump(tester, const AdminSwapRequestsPage(), db, size);
      expect(tester.takeException(), isNull);
      expect(find.widgetWithText(FilledButton, 'Approve'), findsOneWidget);
      expect(find.widgetWithText(OutlinedButton, 'Reject'), findsOneWidget);

      await tester.tap(find.widgetWithText(OutlinedButton, 'Reject'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Short on staff');
      await tester.tap(find.widgetWithText(FilledButton, 'Reject'));
      await tester.pumpAndSettle();

      final d = (await db.collection('swapRequests').doc('s1').get()).data()!;
      expect(d['status'], 'rejected');
      expect(d['adminNotes'], 'Short on staff');
      expect(d['actedBy'], 'boss');
      expect(find.textContaining("Manager's note: Short on staff"),
          findsOneWidget);
    });

    testWidgets('leave: approving with no shifts records the note (${w}px)',
        (tester) async {
      final db = await _db();
      await _pump(tester, const AdminLeaveRequestsPage(), db, size);
      expect(tester.takeException(), isNull);
      await tester.tap(find.widgetWithText(FilledButton, 'Approve'));
      await tester.pumpAndSettle();
      expect(find.textContaining('has no shifts during this leave'),
          findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Enjoy');
      await tester.tap(find.widgetWithText(FilledButton, 'Approve').last);
      await tester.pumpAndSettle();

      final d = (await db.collection('leaveRequests').doc('l1').get()).data()!;
      expect(d['status'], 'approved');
      expect(d['adminNotes'], 'Enjoy');
    });
  }
}
