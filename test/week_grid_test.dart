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
import 'package:intl/intl.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/widgets/week_grid.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/dialogs/assignment_dialog.dart';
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

class _SeededVm extends SchedulerViewModel {
  _SeededVm(SchedulerState seed)
      : super(
            repository: _NoRepo(),
            firestore: _NoFirestore(),
            currentUserId: 'test') {
    state = seed;
    adoptProposedAssignments(seed.schedule!.assignments);
  }

  @override
  Future<void> loadWeek(DateTime weekStart) async {}
}

final _monday = DateTimeUtils.getStartOfWeek(DateTime.now());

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

ScheduleAssignment _shift(String id, String emp, int dayOffset) {
  final start =
      DateTime(_monday.year, _monday.month, _monday.day + dayOffset, 8);
  return ScheduleAssignment(
    id: id,
    employeeId: emp,
    areaId: 'a',
    startDateTime: start,
    endDateTime: start.add(const Duration(hours: 8)),
    shiftTemplateId: 't',
    scheduledDate: DateTime(start.year, start.month, start.day),
    status: AssignmentStatus.draft,
    createdBy: 'test',
    updatedBy: 'test',
  );
}

SchedulerState _seed(List<ScheduleAssignment> assignments) {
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
    weekStart: _monday,
    schedule: WeeklySchedule(
      id: 'w',
      weekStartDate: _monday,
      weekEndDate: _monday.add(const Duration(days: 6, hours: 23)),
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
      for (final d in [DateTime.saturday, DateTime.sunday])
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

ProviderContainer _container(SchedulerState seed) {
  final c = ProviderContainer(overrides: [
    schedulerViewModelProvider.overrideWith((ref) => _SeededVm(seed)),
  ]);
  addTearDown(c.dispose);
  return c;
}

Future<void> _pump(WidgetTester tester, ProviderContainer c) async {
  tester.view.physicalSize = const Size(1300, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: c,
    child: MaterialApp(
      theme: AppTheme.light,
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Scaffold(
        body: SingleChildScrollView(
          child: WeekGrid(
            days: [for (var i = 0; i < 7; i++) _monday.add(Duration(days: i))],
            onOpenAssignment: (_) {},
            onAddShift: (_, __) {},
            onOpenDay: (_) {},
          ),
        ),
      ),
    ),
  ));
  await tester.pumpAndSettle();
}

List<ScheduleAssignment> _all(ProviderContainer c) =>
    c.read(schedulerViewModelProvider).schedule!.assignments;

Offset _dayColumn(WidgetTester tester, int offset) => tester.getCenter(find
    .text(DateFormat('d MMM', 'en').format(_monday.add(Duration(days: offset))))
    .first);

Future<void> _dragTo(WidgetTester tester, Finder from, Offset to) async {
  final g = await tester.startGesture(tester.getCenter(from));
  await tester.pump(const Duration(milliseconds: 400)); // long press on touch
  await g.moveTo(to);
  await tester.pump();
  await g.up();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('every person and their shifts are shown in one table',
      (tester) async {
    final c = _container(_seed([_shift('s1', 'e1', 0), _shift('s2', 'e2', 1)]));
    await _pump(tester, c);
    for (final n in ['Name e1', 'Name e2', 'Name e3']) {
      expect(find.text(n), findsOneWidget);
    }
    expect(find.text('Emergency'), findsWidgets);
    // 8h is the normal day from the settings: no extra hours (F9).
    expect(find.textContaining('extra'), findsNothing);
    // Coverage footer: Monday 1 of 2 needed.
    expect(find.textContaining('1/2'), findsWidgets);
  });

  testWidgets('dragging a shift to an empty cell moves it to that person/day',
      (tester) async {
    final c = _container(_seed([_shift('s1', 'e1', 0)]));
    await _pump(tester, c);
    final rowE3 = tester.getCenter(find.text('Name e3'));
    await _dragTo(tester, _chip, Offset(_dayColumn(tester, 2).dx, rowE3.dy));
    final s = _all(c).single;
    expect(s.employeeId, 'e3');
    expect(
        s.scheduledDate.weekday, _monday.add(const Duration(days: 2)).weekday);
    expect(s.startDateTime.hour, 8);
    expect(find.text('Shift moved'), findsOneWidget);
  });

  testWidgets('dropping on another shift swaps the two people', (tester) async {
    final c = _container(_seed([_shift('s1', 'e1', 0), _shift('s2', 'e2', 0)]));
    await _pump(tester, c);
    final rowE2 = tester.getCenter(find.text('Name e2'));
    await _dragTo(tester, _chip, Offset(_dayColumn(tester, 0).dx, rowE2.dy));
    final byId = {for (final a in _all(c)) a.id: a.employeeId};
    expect(byId, {'s1': 'e2', 's2': 'e1'});
    expect(find.text('Shifts swapped'), findsOneWidget);
  });

  testWidgets('F9: a normal 8-hour shift shows no extra hours', (tester) async {
    final c = _container(_seed([_shift('s1', 'e1', 0)]));
    await _pump(tester, c);
    expect(find.textContaining('extra'), findsNothing);
  });

  group('F14: add-shift dialog', () {
    Future<void> open(WidgetTester tester, ProviderContainer c, String emp) =>
        tester.pumpWidget(UncontrolledProviderScope(
          container: c,
          child: MaterialApp(
            locale: const Locale('en'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: Scaffold(
              body: AssignmentDialog(
                initialDate: _monday,
                initialEmployeeId: emp,
                employees: c.read(schedulerViewModelProvider).employees,
                areas: c.read(schedulerViewModelProvider).areas,
              ),
            ),
          ),
        ));

    testWidgets('starts as the first usual shift', (tester) async {
      final c = _container(_seed([_shift('s1', 'e1', 0)]));
      await open(tester, c, 'e3');
      await tester.pumpAndSettle();
      expect(find.text('Morning • 08:00–16:00'), findsOneWidget);
      expect(find.text('Already working at that time'), findsNothing);
    });

    testWidgets('warns at once when the shift breaks a rule', (tester) async {
      final c = _container(_seed([_shift('s1', 'e1', 0)]));
      await open(tester, c, 'e1');
      await tester.pumpAndSettle();
      expect(find.text('Already working at that time'), findsOneWidget);
    });
  });
}

/// The first shift chip (chips carry a tooltip; place names in the footer
/// do not).
final _chip = find
    .descendant(of: find.byType(Tooltip), matching: find.text('Emergency'))
    .first;
