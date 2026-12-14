import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reception_workforce_scheduler/core/providers.dart';
import 'package:reception_workforce_scheduler/core/session_providers.dart';
import 'package:reception_workforce_scheduler/core/theme/app_theme.dart';
import 'package:reception_workforce_scheduler/features/dashboard/presentation/pages/admin_dashboard_page.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/providers/scheduler_providers.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';

void main() {
  testWidgets('the dashboard loads again after signing in', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final container = ProviderContainer(overrides: [
      firebaseFirestoreProvider.overrideWithValue(FakeFirebaseFirestore()),
    ]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.light,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: const AdminDashboardPage(),
      ),
    ));
    await tester.pumpAndSettle();
    expect(container.read(schedulerViewModelProvider).schedule, isNotNull);

    // Signing in makes a fresh, empty view model.
    container.read(authEpochProvider.notifier).state++;
    await tester.pumpAndSettle();
    expect(container.read(schedulerViewModelProvider).schedule, isNotNull,
        reason: 'the new copy must be loaded, not left empty');
  });
}
