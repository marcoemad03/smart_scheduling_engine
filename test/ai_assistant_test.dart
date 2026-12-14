import 'package:reception_workforce_scheduler/core/utils/date_time_utils.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reception_workforce_scheduler/core/constants/enums.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/entities/schedule_entities.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/services/assistant_engine.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/services/scheduling_assistant_commands.dart';
import 'package:reception_workforce_scheduler/features/settings/domain/entities/system_settings.dart';
import 'package:reception_workforce_scheduler/features/employees/domain/entities/employee.dart';
import 'package:reception_workforce_scheduler/features/areas/domain/entities/reception_area.dart';

Employee _emp(String id, String first,
    {List<String> areas = const [], double maxHours = 48}) {
  return Employee(
    id: id,
    firstName: first,
    lastName: 'Test',
    email: '$id@x.com',
    phone: '',
    hireDate: DateTime(2020),
    maxWeeklyHours: maxHours,
    preferredAreaIds: areas,
    isActive: true,
  );
}

ReceptionArea _area(String id) => ReceptionArea(
      areaId: id.toLowerCase(),
      name: id,
      description: '',
      orderIndex: 1,
      isActive: true,
    );

DateTime _monday() {
  return DateTimeUtils.getStartOfWeek(DateTime.now());
}

ScheduleAssignment _a(String id, String empId, String areaId, int dayOffset,
    int startMin, int endMin) {
  final day = _monday().add(Duration(days: dayOffset));
  return ScheduleAssignment(
    id: id,
    employeeId: empId,
    areaId: areaId,
    scheduledDate: day,
    startDateTime: endMin <= startMin
        ? day.add(Duration(minutes: startMin))
        : day.add(Duration(minutes: startMin)),
    endDateTime: endMin <= startMin
        ? day.add(Duration(days: 1, minutes: endMin))
        : day.add(Duration(minutes: endMin)),
    createdBy: 'admin',
    updatedBy: 'admin',
    status: AssignmentStatus.draft,
  );
}

SystemSettings _settings() => SystemSettings(
      settingsId: 'default',
      maxWeeklyHours: 48,
      workingHoursStart: 0,
      workingHoursEnd: 1440,
      allowCustomSchedules: true,
      enableAttendanceTracking: false,
      timezone: 'UTC',
      weekStartDay: 1,
      updatedAt: DateTime(2024),
      updatedBy: 'test',
    );

List<Employee> get _staff => [
      _emp('ahmed', 'Ahmed'),
      _emp('mohamed', 'Mohamed'),
      _emp('mina', 'Mina'),
      _emp('sara', 'Sara'),
    ];

List<ReceptionArea> get _areas =>
    [_area('Window'), _area('Clinics'), _area('Emergency')];

void main() {
  group('RuleBasedCommandInterpreter', () {
    const interpreter = RuleBasedCommandInterpreter();

    InterpreterResult parse(String text) => interpreter.interpret(
        request: text, employees: _staff, areas: _areas, weekStart: _monday());

    test('parses day-off request', () {
      final r = parse('Make Ahmed off on Tuesday.');
      expect(r.commands.single, isA<SetDayOffCommand>());
      final c = r.commands.single as SetDayOffCommand;
      expect(c.employeeId, 'ahmed');
      expect(c.date.weekday, DateTime.tuesday);
    });

    test('parses move request with area', () {
      final r = parse('Move Mohamed from Window to Clinics on Wednesday.');
      expect(r.commands.single, isA<MoveAssignmentAreaCommand>());
      final c = r.commands.single as MoveAssignmentAreaCommand;
      expect(c.employeeId, 'mohamed');
      expect(c.fromAreaId, 'window');
      expect(c.newAreaId, 'clinics');
      expect(c.date.weekday, DateTime.wednesday);
    });

    test('parses additional coverage with count and time window', () {
      final r =
          parse('I need two additional employees from 8 AM to 3 PM on Friday.');
      expect(r.commands.single, isA<AddCoverageCommand>());
      final c = r.commands.single as AddCoverageCommand;
      expect(c.count, 2);
      expect(c.startMinute, 480);
      expect(c.endMinute, 900);
      expect(c.date.weekday, DateTime.friday);
    });

    test('parses night restriction', () {
      final r = parse('Do not assign Mina to night shifts this week.');
      expect(r.commands.single, isA<RestrictNightShiftsCommand>());
      final c = r.commands.single as RestrictNightShiftsCommand;
      expect(c.employeeId, 'mina');
    });

    test('parses generate command', () {
      final r = parse('Generate the best schedule for next week.');
      expect(r.commands.single, isA<GenerateBestScheduleCommand>());
    });

    test('returns note for unparseable input', () {
      final r = parse('hello world something random');
      expect(r.commands, isEmpty);
      expect(r.notes, isNotEmpty);
    });
  });

  group('AssistantEngine', () {
    AssistantEngine engine(WeeklySchedule base) => AssistantEngine(
          settings: _settings(),
          employees: _staff,
          areas: _areas,
          requirements: const [],
          baseSchedule: base,
          currentUserId: 'admin',
        );

    WeeklySchedule baseWith(List<ScheduleAssignment> assignments) {
      final ws = _monday();
      return WeeklySchedule(
        id: 'w',
        weekStartDate: ws,
        weekEndDate: ws.add(const Duration(days: 6)),
        version: 1,
        status: ScheduleStatus.draft,
        createdBy: 'admin',
        assignments: assignments,
      );
    }

    test('day off removes only that employee\'s assignments that day', () {
      const tuesday = 1;
      final base = baseWith([
        _a('a1', 'ahmed', 'window', tuesday, 480, 900),
        _a('a2', 'mohamed', 'window', tuesday, 480, 900),
        _a('a3', 'ahmed', 'clinics', 2, 480, 900), // Wednesday - untouched
      ]);
      final proposal = engine(base).execute([
        SetDayOffCommand(
            employeeId: 'ahmed',
            employeeName: 'Ahmed',
            date: _monday().add(const Duration(days: tuesday))),
      ]);

      expect(proposal.removed.map((r) => r.id), ['a1']);
      expect(proposal.proposedDraft.assignments.map((a) => a.id),
          containsAll(['a2', 'a3']));
    });

    test('move changes area of matching assignment only', () {
      final base = baseWith([
        _a('a1', 'mohamed', 'window', 2, 480, 900),
        _a('a2', 'mohamed', 'window', 3, 480, 900),
      ]);
      final proposal = engine(base).execute([
        MoveAssignmentAreaCommand(
          employeeId: 'mohamed',
          employeeName: 'Mohamed',
          date: _monday().add(const Duration(days: 2)),
          newAreaId: 'clinics',
          newAreaName: 'Clinics',
          fromAreaId: 'window',
        ),
      ]);

      expect(proposal.modified.length, 1);
      final updated = proposal.modified.single.$2;
      expect(updated.areaId, 'clinics');
      // Wednesday untouched.
      expect(
          proposal.proposedDraft.assignments
              .singleWhere((a) => a.id == 'a2')
              .areaId,
          'window');
    });

    test('extra coverage assigns eligible, non-busy employees', () {
      const friday = 4;
      final base = baseWith([
        _a('busy1', 'ahmed', 'window', friday, 480, 900),
        _a('other-day', 'mina', 'window', 0, 480, 900),
      ]);
      final proposal = engine(base).execute([
        AddCoverageCommand(
          date: _monday().add(const Duration(days: friday)),
          startMinute: 480,
          endMinute: 900,
          areaId: 'window',
          areaName: 'Window',
          count: 2,
        ),
      ]);

      expect(proposal.added.length, 2);
      final addedIds = proposal.added.map((a) => a.employeeId).toSet();
      expect(addedIds.contains('ahmed'), isFalse); // already busy
      expect(addedIds.length, 2);
      for (final a in proposal.added) {
        expect(a.areaId, 'window');
        expect(a.startDateTime.hour, 8);
        expect(a.endDateTime.hour, 15);
      }
    });

    test('night restriction removes overnight shifts for that employee', () {
      final base = baseWith([
        _a('n1', 'mina', 'emergency', 1, 1320, 360), // overnight
        _a('d1', 'mina', 'window', 2, 480, 900), // day - untouched
        _a('n2', 'sara', 'emergency', 1, 1320, 360), // other emp - untouched
      ]);
      final proposal = engine(base).execute([
        const RestrictNightShiftsCommand(
            employeeId: 'mina', employeeName: 'Mina'),
      ]);

      expect(proposal.removed.map((r) => r.id), ['n1']);
      final remaining = proposal.proposedDraft.assignments.map((a) => a.id);
      expect(remaining, containsAll(['d1', 'n2']));
    });

    test('proposal surfaces validation results without writing anywhere', () {
      final base = baseWith([
        _a('a1', 'ahmed', 'window', 1, 480, 900),
        _a('overlap', 'ahmed', 'clinics', 1, 500, 800),
      ]);
      final proposal = engine(base).execute([]);

      expect(
        proposal.conflicts
            .any((c) => c.type == ConflictType.employeeTimeOverlap),
        isTrue,
      );
      expect(proposal.isFullyValid, isFalse);
    });

    test('generate replaces the whole schedule via the generator', () {
      final base = baseWith([_a('old1', 'ahmed', 'window', 0, 480, 900)]);
      final proposal = engine(base).execute([
        GenerateBestScheduleCommand(weekStart: _monday()),
      ]);
      expect(proposal.removed.map((r) => r.id), ['old1']);
      expect(proposal.proposedDraft.status, ScheduleStatus.draft);
    });
  });

  group('Egyptian Arabic requests', () {
    const interpreter = RuleBasedCommandInterpreter();
    final staff = [
      _emp('ahmed', 'أحمد'),
      _emp('mohamed', 'محمد'),
      _emp('mina', 'مينا'),
    ];
    final areas = [
      ReceptionArea(
          areaId: 'clinics',
          name: 'العيادات',
          description: '',
          orderIndex: 1,
          isActive: true),
      ReceptionArea(
          areaId: 'window',
          name: 'الشباك',
          description: '',
          orderIndex: 2,
          isActive: true),
    ];
    final week = _monday(); // Saturday start
    InterpreterResult parse(String text, {DateTime? today}) =>
        interpreter.interpret(
            request: text,
            employees: staff,
            areas: areas,
            weekStart: week,
            today: today);

    test('day off with a colloquial day name', () {
      final r = parse('خلي احمد اجازه يوم التلات');
      expect(r.arabic, isTrue);
      final c = r.commands.single as SetDayOffCommand;
      expect(c.employeeId, 'ahmed');
      expect(c.date.weekday, DateTime.tuesday);
    });

    test('«بكره» is read from today', () {
      final r =
          parse('أحمد مش جاي بكره', today: week.add(const Duration(days: 2)));
      final c = r.commands.single as SetDayOffCommand;
      expect(c.date, week.add(const Duration(days: 3)));
    });

    test('move with «لـ» before the area', () {
      final r = parse('انقل محمد للعيادات يوم الأربعاء');
      final c = r.commands.single as MoveAssignmentAreaCommand;
      expect(c.employeeId, 'mohamed');
      expect(c.newAreaId, 'clinics');
      expect(c.date.weekday, DateTime.wednesday);
    });

    test('extra people with Arabic times', () {
      final r = parse('عاوز ٢ زيادة من 8 الصبح لـ 3 العصر يوم الخميس');
      final c = r.commands.single as AddCoverageCommand;
      expect(c.count, 2);
      expect(c.startMinute, 480);
      expect(c.endMinute, 900);
      expect(c.date.weekday, DateTime.thursday);
    });

    test('«من 8 لـ 3» without markers means until the afternoon', () {
      final r = parse('محتاج اتنين كمان من 8 ل 3 يوم السبت');
      final c = r.commands.single as AddCoverageCommand;
      expect(c.count, 2);
      expect(c.endMinute, 900);
      expect(c.date.weekday, DateTime.saturday);
    });

    test('no nights for someone', () {
      final r = parse('ما تحطش مينا بالليل');
      expect(
          (r.commands.single as RestrictNightShiftsCommand).employeeId, 'mina');
    });

    test('swap two people on a day', () {
      final r = parse('بدّل أحمد ومحمد يوم الخميس');
      final c = r.commands.single as SwapEmployeesCommand;
      expect({c.firstId, c.secondId}, {'ahmed', 'mohamed'});
      expect(c.date!.weekday, DateTime.thursday);
    });

    test('clear a day, build from zero, fill gaps', () {
      expect(parse('فضّي يوم الحد').commands.single, isA<ClearShiftsCommand>());
      expect(parse('ابني الجدول من الصفر').commands.single,
          isA<GenerateBestScheduleCommand>());
      expect(parse('املا النواقص').commands.single, isA<FillGapsCommand>());
    });

    test('questions do not change anything', () {
      expect(parse('مين شغال يوم الخميس؟').question, isA<WhoWorksQuestion>());
      final h = parse('احمد شغال كام ساعة؟').question as HoursQuestion;
      expect(h.employeeId, 'ahmed');
      expect(parse('فين النقص؟').question, isA<GapsQuestion>());
    });

    test('unclear request explains what to write, in Arabic', () {
      final r = parse('ازيك عامل ايه');
      expect(r.commands, isEmpty);
      expect(r.notes.single, contains('جرّب'));
    });
  });

  group('AssistantEngine new commands', () {
    WeeklySchedule base(List<ScheduleAssignment> a) => WeeklySchedule(
          id: 'w',
          weekStartDate: _monday(),
          weekEndDate: _monday().add(const Duration(days: 6)),
          version: 1,
          status: ScheduleStatus.draft,
          createdBy: 'admin',
          assignments: a,
        );
    AssistantEngine engine(WeeklySchedule b) => AssistantEngine(
          settings: _settings(),
          employees: _staff,
          areas: _areas,
          requirements: const [],
          baseSchedule: b,
          currentUserId: 'admin',
        );

    test('swap exchanges the two people only on that day', () {
      final b = base([
        _a('x', 'ahmed', 'window', 2, 480, 900),
        _a('y', 'mina', 'clinics', 2, 600, 960),
        _a('z', 'ahmed', 'window', 3, 480, 900),
      ]);
      final p = engine(b).execute([
        SwapEmployeesCommand(
            firstId: 'ahmed',
            firstName: 'Ahmed',
            secondId: 'mina',
            secondName: 'Mina',
            date: _monday().add(const Duration(days: 2))),
      ], arabic: true);
      final byId = {for (final a in p.proposedDraft.assignments) a.id: a};
      expect(byId['x']!.employeeId, 'mina');
      expect(byId['y']!.employeeId, 'ahmed');
      expect(byId['z']!.employeeId, 'ahmed');
      expect(p.explanations.single, contains('اتبدّل'));
    });

    test('clear day removes only that day', () {
      final b = base([
        _a('x', 'ahmed', 'window', 2, 480, 900),
        _a('z', 'ahmed', 'window', 3, 480, 900),
      ]);
      final p = engine(b).execute(
          [ClearShiftsCommand(date: _monday().add(const Duration(days: 2)))]);
      expect(p.proposedDraft.assignments.map((a) => a.id), ['z']);
    });
  });
}
