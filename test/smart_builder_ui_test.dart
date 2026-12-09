import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reception_workforce_scheduler/core/constants/enums.dart';
import 'package:reception_workforce_scheduler/core/theme/app_theme.dart';
import 'package:reception_workforce_scheduler/core/utils/date_time_utils.dart';
import 'package:reception_workforce_scheduler/features/areas/domain/entities/reception_area.dart';
import 'package:reception_workforce_scheduler/features/employees/domain/entities/employee.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/entities/schedule_entities.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/repositories/schedule_repository.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/providers/scheduler_providers.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/viewmodels/scheduler_view_model.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/widgets/smart_builder.dart';
import 'package:reception_workforce_scheduler/features/settings/domain/entities/system_settings.dart';
import 'package:reception_workforce_scheduler/features/shifts/domain/entities/shift_template.dart';
import 'package:reception_workforce_scheduler/features/staffing/domain/entities/staffing_requirement.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';

class _NoFirestore implements FirebaseFirestore {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _NoRepo implements ScheduleRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

/// A view model seeded with in-memory data; it never touches Firebase.
class _SeededVm extends SchedulerViewModel {
  _SeededVm(SchedulerState seed)
      : super(
            repository: _NoRepo(),
            firestore: _NoFirestore(),
            currentUserId: 'test') {
    state = seed;
    adoptProposedAssignments(seed.schedule!.assignments); // recompute coverage
  }

  @override
  Future<void> loadWeek(DateTime weekStart) async {}
}

Employee _emp(String id) => Employee(
      id: id,
      firstName: 'Name',
      lastName: id,
      email: '$id@x.com',
      phone: '',
      hireDate: DateTime(2020),
      maxWeeklyHours: 48,
      preferredAreaIds: const [],
      isActive: true,
    );

SchedulerState _seed({required List<ScheduleAssignment> assignments}) {
  final monday = DateTimeUtils.getStartOfWeek(DateTime.now());
  final template = ShiftTemplateEntity(
    templateId: 't',
    name: 'Morning',
    startMinute: 480,
    durationMinutes: 480,
    isNightShift: false,
    colorValue: 0xFF000000,
    isActive: true,
    createdAt: DateTime(2020),
    updatedAt: DateTime(2020),
  );
  return SchedulerState(
    weekStart: monday,
    schedule: WeeklySchedule(
      id: 'w',
      weekStartDate: monday,
      weekEndDate: monday.add(const Duration(days: 6, hours: 23)),
      version: 1,
      status: ScheduleStatus.draft,
      createdBy: 'test',
      assignments: assignments,
    ),
    employees: [_emp('e1'), _emp('e2'), _emp('e3')],
    areas: [
      ReceptionArea(
          areaId: 'a',
          name: 'Emergency',
          description: '',
          orderIndex: 1,
          isActive: true),
    ],
    settings: SystemSettings.defaults(updatedBy: 'test'),
    shiftTemplates: [template],
    staffingRequirements: [
      for (final d in [1, 2])
        StaffingRequirementEntity(
          requirementId: 'r$d',
          areaId: 'a',
          dayOfWeek: d,
          shiftTemplateId: 't',
          requiredCount: 2,
        ),
    ],
  );
}

Future<ProviderContainer> _pump(
  WidgetTester tester,
  SchedulerState seed,
  Widget Function(BuildContext) opener, {
  Locale locale = const Locale('en'),
  Size size = const Size(1100, 900),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final container = ProviderContainer(overrides: [
    schedulerViewModelProvider.overrideWith((ref) => _SeededVm(seed)),
  ]);
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      theme: AppTheme.light,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Scaffold(body: Builder(builder: opener)),
    ),
  ));
  return container;
}

void main() {
  for (final locale in const [Locale('en'), Locale('ar')]) {
    for (final size in const [Size(1100, 900), Size(390, 800)]) {
      testWidgets(
          'wizard: choose, preview, apply (${locale.languageCode}, ${size.width.toInt()}px)',
          (tester) async {
        final container = await _pump(
          tester,
          _seed(assignments: const []),
          (ctx) => TextButton(
              onPressed: () => showSmartBuilder(ctx), child: const Text('open')),
          locale: locale,
          size: size,
        );
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        final l10n = AppLocalizations.of(tester.element(find.byType(Dialog)))!;
        expect(find.text(l10n.sbModeRebuild), findsOneWidget);
        // Nothing on the board yet, so "fill the gaps" is not selectable.
        expect(find.text(l10n.sbModeFill), findsOneWidget);

        await tester.tap(find.text(l10n.sbPreview));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text(l10n.sbApply), findsOneWidget);
        expect(find.text(l10n.sbFairness), findsOneWidget);

        // Preview must not touch the draft.
        expect(
            container.read(schedulerViewModelProvider).schedule!.assignments,
            isEmpty);

        await tester.tap(find.text(l10n.sbApply));
        await tester.pumpAndSettle();
        expect(
            container
                .read(schedulerViewModelProvider)
                .schedule!
                .assignments,
            isNotEmpty);
        expect(find.byType(SnackBarAction), findsOneWidget);

        // Undo puts the empty board back.
        await tester.tap(find.byType(SnackBarAction));
        await tester.pumpAndSettle();
        expect(
            container.read(schedulerViewModelProvider).schedule!.assignments,
            isEmpty);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('excluding a person keeps them out of the plan', (tester) async {
    final container = await _pump(
      tester,
      _seed(assignments: const []),
      (ctx) => TextButton(
          onPressed: () => showSmartBuilder(ctx), child: const Text('open')),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    final l10n = AppLocalizations.of(tester.element(find.byType(Dialog)))!;

    await tester.tap(find.text(l10n.sbPeopleTitle));
    await tester.pumpAndSettle();
    final chip = find.widgetWithText(FilterChip, 'Name e3');
    await tester.ensureVisible(chip);
    await tester.pumpAndSettle();
    await tester.tap(chip);
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.sbPreview));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.sbApply));
    await tester.pumpAndSettle();

    final all = container.read(schedulerViewModelProvider).schedule!.assignments;
    expect(all, isNotEmpty);
    expect(all.any((a) => a.employeeId == 'e3'), isFalse);
  });

  testWidgets('gap fixer lists gaps and one tap assigns a person',
      (tester) async {
    final container = await _pump(
      tester,
      _seed(assignments: const []),
      (ctx) => TextButton(
          onPressed: () => showGapFixer(ctx), child: const Text('open')),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    final l10n = AppLocalizations.of(tester.element(find.byType(ListView)))!;
    expect(find.text(l10n.sbAutoFillAll), findsOneWidget);

    final before = container
        .read(schedulerViewModelProvider)
        .weekCoverage!
        .totalMissing;
    expect(before, 4); // 2 days x 2 people

    await tester.tap(find.byType(ExpansionTile).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.add_circle_outline).first);
    await tester.pumpAndSettle();

    final after = container
        .read(schedulerViewModelProvider)
        .weekCoverage!
        .totalMissing;
    expect(after, before - 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('gap fixer shows the all-clear when nothing is missing',
      (tester) async {
    final monday = DateTimeUtils.getStartOfWeek(DateTime.now());
    ScheduleAssignment shift(String emp, int dayOffset) {
      final day = monday.add(Duration(days: dayOffset));
      return ScheduleAssignment(
        id: '$emp-$dayOffset',
        employeeId: emp,
        areaId: 'a',
        scheduledDate: day,
        startDateTime: day.add(const Duration(hours: 8)),
        endDateTime: day.add(const Duration(hours: 16)),
        shiftTemplateId: 't',
        status: AssignmentStatus.draft,
        createdBy: 'test',
        updatedBy: 'test',
      );
    }

    await _pump(
      tester,
      _seed(assignments: [
        for (final d in [0, 1])
          for (final e in ['e1', 'e2']) shift(e, d),
      ]),
      (ctx) => TextButton(
          onPressed: () => showGapFixer(ctx), child: const Text('open')),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    final l10n = AppLocalizations.of(tester.element(find.byType(ListView)))!;
    expect(find.text(l10n.sbGapsEmpty), findsOneWidget);
  });
}
