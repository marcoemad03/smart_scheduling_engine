import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:reception_workforce_scheduler/core/constants/enums.dart';
import 'package:reception_workforce_scheduler/core/theme/app_theme.dart';
import 'package:reception_workforce_scheduler/core/utils/date_time_utils.dart';
import 'package:reception_workforce_scheduler/features/areas/domain/entities/reception_area.dart';
import 'package:reception_workforce_scheduler/features/employees/domain/entities/employee.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/entities/schedule_entities.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/repositories/schedule_repository.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/pages/employee_reports_page.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/providers/scheduler_providers.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/viewmodels/scheduler_view_model.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/widgets/whatsapp_sender.dart';
import 'package:reception_workforce_scheduler/features/settings/domain/entities/system_settings.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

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
  }

  @override
  Future<void> loadWeek(DateTime weekStart) async {}
}

class _FakeLauncher extends UrlLauncherPlatform
    with MockPlatformInterfaceMixin {
  final launched = <String>[];

  @override
  LinkDelegate? get linkDelegate => null;

  @override
  Future<bool> canLaunch(String url) async => true;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    launched.add(url);
    return true;
  }
}

final _monday = DateTimeUtils.getStartOfWeek(DateTime.now());

Employee _emp(String id, String first, String phone) => Employee(
      id: id,
      firstName: first,
      lastName: 'Tester',
      email: '$id@x.com',
      phone: phone,
      hireDate: DateTime(2020),
      maxWeeklyHours: 48,
      preferredAreaIds: const [],
      isActive: true,
    );

ScheduleAssignment _shift(String id, String emp, int day) {
  final s = DateTime(_monday.year, _monday.month, _monday.day + day, 8);
  return ScheduleAssignment(
    id: id,
    employeeId: emp,
    areaId: 'a',
    startDateTime: s,
    endDateTime: s.add(const Duration(hours: 8)),
    scheduledDate: DateTime(s.year, s.month, s.day),
    status: AssignmentStatus.published,
    createdBy: 't',
    updatedBy: 't',
  );
}

SchedulerState _seed() => SchedulerState(
      weekStart: _monday,
      schedule: WeeklySchedule(
        id: 'w',
        weekStartDate: _monday,
        weekEndDate: _monday.add(const Duration(days: 6, hours: 23)),
        version: 1,
        status: ScheduleStatus.published,
        createdBy: 't',
        assignments: [
          _shift('s1', 'e1', 0),
          _shift('s2', 'e1', 1),
          _shift('s3', 'e2', 0),
          _shift('s4', 'e3', 2),
        ],
      ),
      employees: [
        _emp('e1', 'Mona', '01001234567'),
        _emp('e2', 'Omar', ''),
        _emp('e3', 'Sara', '12'),
        _emp('e4', 'Idle', '01001234568'),
      ],
      areas: [
        ReceptionArea(
            areaId: 'a',
            name: 'Emergency',
            description: '',
            orderIndex: 1,
            isActive: true),
      ],
      settings: SystemSettings.defaults(updatedBy: 't'),
    );

Future<ProviderContainer> _pump(WidgetTester tester, Widget home,
    {Locale locale = const Locale('en'),
    Size size = const Size(1100, 900)}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final c = ProviderContainer(overrides: [
    schedulerViewModelProvider.overrideWith((ref) => _SeededVm(_seed())),
  ]);
  addTearDown(c.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: c,
    child: MaterialApp(
      theme: AppTheme.light,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: home,
    ),
  ));
  await tester.pumpAndSettle();
  return c;
}

void main() {
  for (final locale in const [Locale('en'), Locale('ar')]) {
    for (final size in const [Size(1100, 900), Size(390, 800)]) {
      final tag = '${locale.languageCode}, ${size.width.toInt()}px';

      testWidgets('report page shows every name clearly ($tag)',
          (tester) async {
        await _pump(tester, const EmployeeReportsPage(),
            locale: locale, size: size);
        expect(tester.takeException(), isNull);
        expect(find.text('Mona Tester'), findsOneWidget);
        expect(find.text('Omar Tester'), findsOneWidget);
        expect(find.text('Sara Tester'), findsOneWidget);
      });

      testWidgets('sender lists people with phone status ($tag)',
          (tester) async {
        await _pump(
            tester,
            Builder(
                builder: (ctx) => Scaffold(
                    body: TextButton(
                        onPressed: () => showWhatsAppSender(ctx),
                        child: const Text('open')))),
            locale: locale,
            size: size);
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        // On a phone the list starts below the group-picture button.
        final list = find.byType(Scrollable).last;
        for (final name in ['Mona Tester', 'Omar Tester']) {
          await tester.scrollUntilVisible(find.text(name), 200,
              scrollable: list);
          expect(find.text(name), findsOneWidget);
        }
        // Idle has no shifts, so they are not listed.
        expect(find.text('Idle Tester'), findsNothing);
      });
    }
  }

  testWidgets('sending opens a wa.me chat with only that person\'s shifts',
      (tester) async {
    final fake = _FakeLauncher();
    UrlLauncherPlatform.instance = fake;
    final c = await _pump(
        tester,
        Builder(
            builder: (ctx) => Scaffold(
                body: TextButton(
                    onPressed: () => showWhatsAppSender(ctx),
                    child: const Text('open')))));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('No phone number on file'), findsOneWidget);
    expect(find.text('The phone number is not valid'), findsOneWidget);
    expect(find.text('0 of 1 chats opened'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Send').first);
    await tester.pumpAndSettle();

    expect(fake.launched, hasLength(1));
    final uri = Uri.parse(fake.launched.single);
    expect(uri.host, 'wa.me');
    expect(uri.path, '/201001234567'); // 0100… with the default country code 20
    final text = uri.queryParameters['text']!;
    expect(text, contains('Mona'));
    expect(text, contains('08:00'));
    expect(text, contains('16:00'));
    expect(text, contains('Emergency'));
    expect(text, isNot(contains('Omar')));
    expect(text, contains('16 hours'));

    expect(find.text('1 of 1 chats opened'), findsOneWidget);
    expect(c.read(whatsappSentProvider), isNotEmpty);
  });

  testWidgets('a changed schedule after sending is flagged', (tester) async {
    UrlLauncherPlatform.instance = _FakeLauncher();
    final c = await _pump(
        tester,
        Builder(
            builder: (ctx) => Scaffold(
                body: TextButton(
                    onPressed: () => showWhatsAppSender(ctx),
                    child: const Text('open')))));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Send').first);
    await tester.pumpAndSettle();
    expect(find.text('Chat opened'), findsOneWidget);

    // Give Mona an extra shift: her fingerprint changes.
    final vm = c.read(schedulerViewModelProvider.notifier);
    final s = c.read(schedulerViewModelProvider).schedule!;
    vm.adoptProposedAssignments([...s.assignments, _shift('s9', 'e1', 4)]);
    await tester.pumpAndSettle();
    expect(find.text('Shifts changed since you sent'), findsOneWidget);
  });
}
