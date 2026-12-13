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
import 'package:reception_workforce_scheduler/features/schedules/domain/services/schedule_generator.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/providers/scheduler_providers.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/viewmodels/scheduler_view_model.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/widgets/studio_board.dart';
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

Future<void> _pumpStudio(WidgetTester tester, ProviderContainer container,
    {Size size = const Size(1100, 900),
    Locale locale = const Locale('en')}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      theme: AppTheme.light,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Scaffold(
        body: SingleChildScrollView(
          child: StudioBoard(
            day: _monday,
            onOpenAssignment: (_) {},
            onAddManual: (_) {},
          ),
        ),
        bottomNavigationBar: StudioTray(day: _monday),
      ),
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  group('drag and drop operations', () {
    test('blockerFor explains why a person cannot take a window', () {
      final c = _container(_seed([_shift('s1', 'e1', 0)]));
      final vm = c.read(schedulerViewModelProvider.notifier);
      final start = DateTime(_monday.year, _monday.month, _monday.day, 10);
      final end = start.add(const Duration(hours: 4));
      expect(vm.blockerFor('e1', 'a', start, end), AssignBlocker.overlap);
      expect(vm.blockerFor('e2', 'a', start, end), isNull);
      // The shift being moved does not block itself.
      expect(vm.blockerFor('e1', 'a', start, end, ignoreAssignmentIds: {'s1'}),
          isNull);
    });

    test('placeShift adds a shift for the dropped person', () async {
      final c = _container(_seed([]));
      final vm = c.read(schedulerViewModelProvider.notifier);
      final start = DateTime(_monday.year, _monday.month, _monday.day, 8);
      await vm.placeShift(
          employeeId: 'e2',
          areaId: 'a',
          start: start,
          end: start.add(const Duration(hours: 8)),
          shiftTemplateId: 't');
      final list = c.read(schedulerViewModelProvider).schedule!.assignments;
      expect(list, hasLength(1));
      expect(list.single.employeeId, 'e2');
      expect(list.single.startDateTime, start);
    });

    test('relocateAssignment moves a shift to another day', () async {
      final c = _container(_seed([_shift('s1', 'e1', 0)]));
      final vm = c.read(schedulerViewModelProvider.notifier);
      final start = DateTime(_monday.year, _monday.month, _monday.day + 1, 8);
      await vm.relocateAssignment('s1',
          areaId: 'a',
          start: start,
          end: start.add(const Duration(hours: 8)),
          shiftTemplateId: 't');
      final a = c.read(schedulerViewModelProvider).schedule!.assignments.single;
      expect(a.scheduledDate.day, start.day);
      expect(a.startDateTime, start);
      expect(a.employeeId, 'e1');
    });

    test('swap gives each shift to the other person', () async {
      final c =
          _container(_seed([_shift('s1', 'e1', 0), _shift('s2', 'e2', 1)]));
      final vm = c.read(schedulerViewModelProvider.notifier);
      expect(vm.swapBlocker('s1', 's2'), isNull);
      await vm.swapAssignmentOwners('s1', 's2');
      final list = c.read(schedulerViewModelProvider).schedule!.assignments;
      expect(list.firstWhere((a) => a.id == 's1').employeeId, 'e2');
      expect(list.firstWhere((a) => a.id == 's2').employeeId, 'e1');
    });

    test('swap is refused when one side would overlap', () {
      // e1 works Mon 08-16 (s1); e2 works Mon 08-16 (s2) and Tue 08-16 (s3).
      // Swapping s1 with s3 puts e2 on Mon twice? no: e2 keeps s2 -> overlap.
      final c = _container(_seed([
        _shift('s1', 'e1', 0),
        _shift('s2', 'e2', 0),
        _shift('s3', 'e2', 1),
      ]));
      final vm = c.read(schedulerViewModelProvider.notifier);
      expect(vm.swapBlocker('s1', 's3'), AssignBlocker.overlap);
    });
  });

  group('studio board', () {
    for (final locale in const [Locale('en'), Locale('ar')]) {
      testWidgets('fits a phone without overflow (${locale.languageCode})',
          (tester) async {
        await _pumpStudio(tester, _container(_seed([_shift('s1', 'e1', 0)])),
            size: const Size(390, 800), locale: locale);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('shows empty seats and every person in the tray',
        (tester) async {
      await _pumpStudio(tester, _container(_seed([])));
      expect(find.text('Emergency'), findsOneWidget);
      expect(find.text('Empty seat: drop a person or tap to choose'),
          findsNWidgets(2));
      expect(find.text('Name e1'), findsOneWidget);
      expect(find.text('Name e3'), findsOneWidget);
    });

    testWidgets('dragging a person onto a shift assigns them', (tester) async {
      final c = _container(_seed([]));
      await _pumpStudio(tester, c);

      final from = tester.getCenter(find.text('Name e1'));
      final to = tester.getCenter(
          find.text('Empty seat: drop a person or tap to choose').first);
      final g = await tester.startGesture(from);
      await g.moveBy(const Offset(0, -20));
      await tester.pump();
      await g.moveTo(to);
      await tester.pump();
      await g.up();
      await tester.pumpAndSettle();

      final list = c.read(schedulerViewModelProvider).schedule!.assignments;
      expect(list, hasLength(1));
      expect(list.single.employeeId, 'e1');
      expect(list.single.startDateTime.hour, 8);
      expect(find.text('Undo'), findsOneWidget);
    });

    testWidgets('undo restores the board', (tester) async {
      final c = _container(_seed([]));
      await _pumpStudio(tester, c);
      final g =
          await tester.startGesture(tester.getCenter(find.text('Name e2')));
      await g.moveBy(const Offset(0, -20));
      await tester.pump();
      await g.moveTo(tester.getCenter(
          find.text('Empty seat: drop a person or tap to choose').first));
      await tester.pump();
      await g.up();
      await tester.pumpAndSettle();
      expect(c.read(schedulerViewModelProvider).schedule!.assignments,
          hasLength(1));

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(c.read(schedulerViewModelProvider).schedule!.assignments, isEmpty);
    });

    testWidgets('a blocked person cannot be dropped and the reason shows',
        (tester) async {
      // e1 is already on Monday 08-16; the second seat of the same block
      // cannot take them again, but a different block window would not exist,
      // so drop e1 onto the remaining empty seat.
      final c = _container(_seed([_shift('s1', 'e1', 0)]));
      await _pumpStudio(tester, c);
      expect(find.text('Empty seat: drop a person or tap to choose'),
          findsOneWidget);

      // The tray chip for e1 says they already work today.
      final chip = find.descendant(
          of: find.byType(StudioTray), matching: find.textContaining('Works'));
      expect(chip, findsOneWidget);

      final g = await tester.startGesture(tester.getCenter(find.descendant(
          of: find.byType(StudioTray), matching: find.text('Name e1'))));
      await g.moveBy(const Offset(0, -20));
      await tester.pump();
      await g.moveTo(tester
          .getCenter(find.text('Empty seat: drop a person or tap to choose')));
      await tester.pump();
      expect(find.text('Already working at that time'), findsOneWidget);
      await g.up();
      await tester.pumpAndSettle();
      expect(c.read(schedulerViewModelProvider).schedule!.assignments,
          hasLength(1));
    });

    testWidgets('dropping a shift on the tray removes it', (tester) async {
      final c = _container(_seed([_shift('s1', 'e1', 0)]));
      await _pumpStudio(tester, c);

      final seat = find.descendant(
          of: find.byType(StudioBoard), matching: find.text('Name e1'));
      final g = await tester.startGesture(tester.getCenter(seat));
      await g.moveBy(const Offset(0, 20));
      await tester.pump();
      expect(find.text('Drop here to remove the shift'), findsWidgets);
      await g.moveTo(const Offset(550, 850));
      await tester.pump();
      await g.up();
      await tester.pumpAndSettle();
      expect(c.read(schedulerViewModelProvider).schedule!.assignments, isEmpty);
    });
  });
}
