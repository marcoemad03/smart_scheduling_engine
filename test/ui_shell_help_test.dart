import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:reception_workforce_scheduler/app/app_shell.dart';
import 'package:reception_workforce_scheduler/core/theme/app_theme.dart';
import 'package:reception_workforce_scheduler/features/help/help_content.dart';
import 'package:reception_workforce_scheduler/features/help/help_page.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

const _adminRoutes = [
  '/admin',
  '/admin/schedules',
  '/admin/builder',
  '/admin/assistant',
  '/admin/employees',
  '/admin/attendance',
  '/admin/leaves',
  '/admin/swaps',
  '/admin/areas',
  '/admin/shifts',
  '/admin/staffing',
  '/admin/settings',
];

const _employeeRoutes = [
  '/employee',
  '/employee/schedule',
  '/employee/availability',
  '/employee/leaves',
  '/employee/swaps',
  '/employee/attendance',
  '/employee/notifications',
  '/employee/profile',
];

Widget _app(Widget home, {Locale locale = const Locale('ar')}) => MaterialApp(
      theme: AppTheme.light,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: home,
    );

void main() {
  group('theme contrast (WCAG AA 4.5:1)', () {
    for (final entry in {
      'light': (AppTheme.light, AppColors.light),
      'dark': (AppTheme.dark, AppColors.dark),
    }.entries) {
      test(entry.key, () {
        final c = entry.value.$1.colorScheme;
        final x = entry.value.$2;
        final pairs = <String, (Color, Color)>{
          'onPrimary/primary': (c.onPrimary, c.primary),
          'onPrimaryContainer/primaryContainer': (
            c.onPrimaryContainer,
            c.primaryContainer
          ),
          'onSurface/surface': (c.onSurface, c.surface),
          'onSurface/background': (c.onSurface, c.surfaceContainerLow),
          'onSurfaceVariant/surface': (c.onSurfaceVariant, c.surface),
          'onSurfaceVariant/background': (
            c.onSurfaceVariant,
            c.surfaceContainerLow
          ),
          'onError/error': (c.onError, c.error),
          'onErrorContainer/errorContainer': (
            c.onErrorContainer,
            c.errorContainer
          ),
          'onInverseSurface/inverseSurface': (
            c.onInverseSurface,
            c.inverseSurface
          ),
          'primary/surface': (c.primary, c.surface),
          'error/surface': (c.error, c.surface),
          'success/successContainer': (x.success, x.successContainer),
          'warning/warningContainer': (x.warning, x.warningContainer),
          'info/infoContainer': (x.info, x.infoContainer),
          'success/surface': (x.success, c.surface),
          'warning/surface': (x.warning, c.surface),
          'onSurface/nightContainer': (c.onSurface, x.nightContainer),
          'onSurface/warningContainer': (c.onSurface, x.warningContainer),
          'onSurface/infoContainer': (c.onSurface, x.infoContainer),
        };
        for (final p in pairs.entries) {
          expect(_contrast(p.value.$1, p.value.$2), greaterThanOrEqualTo(4.5),
              reason: '${entry.key}: ${p.key}');
        }
      });
    }
  });

  group('help content', () {
    test('every navigable route has a topic', () {
      for (final r in [..._adminRoutes, ..._employeeRoutes]) {
        expect(helpTopicForPath(r), isNotNull, reason: r);
      }
    });

    test('nested pages resolve to their parent; dashboards match exactly', () {
      expect(helpTopicForPath('/admin/employees/42')?.id, 'admin-employees');
      expect(helpTopicForPath('/admin')?.id, 'admin-dashboard');
      expect(helpTopicForPath('/admin/unknown'), isNull);
      expect(helpTopicForPath('/employee')?.id, 'employee-home');
    });

    test('ids are unique and every text is filled in both languages', () {
      final ids = kHelpTopics.map((t) => t.id).toList();
      expect(ids.toSet().length, ids.length);
      void check(LText t, String where) {
        expect(t.ar.trim(), isNotEmpty, reason: where);
        expect(t.en.trim(), isNotEmpty, reason: where);
      }

      for (final t in kHelpTopics) {
        check(t.title, t.id);
        check(t.purpose, t.id);
        for (final s in t.steps) {
          check(s, t.id);
        }
        for (final s in t.tips) {
          check(s, t.id);
        }
      }
      for (final s in kAdminQuickStart) {
        check(s, 'quick start');
      }
      for (final g in kGlossary) {
        check(g.term, 'glossary');
        check(g.meaning, 'glossary');
      }
    });

    for (final locale in const [Locale('ar'), Locale('en')]) {
      for (final audience in HelpAudience.values) {
        testWidgets(
            'HelpPage renders (${locale.languageCode}, ${audience.name})',
            (tester) async {
          await tester
              .pumpWidget(_app(HelpPage(audience: audience), locale: locale));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          final first = kHelpTopics.firstWhere((t) => t.audience == audience);
          expect(
              find.text(first.title.of(tester.element(find.byType(HelpPage)))),
              findsWidgets);
        });
      }
    }
  });

  group('app shell', () {
    GoRouter router(String initial) => GoRouter(
          initialLocation: initial,
          routes: [
            ShellRoute(
              builder: (context, state, child) => AppShell(
                helpRoute: '/admin/help',
                groups: const [
                  ShellGroup(label: 'GroupA', items: [
                    ShellItem(
                        icon: Icons.dashboard_outlined,
                        label: 'Home',
                        route: '/admin',
                        pinned: true),
                    ShellItem(
                        icon: Icons.people_outline,
                        label: 'People',
                        route: '/admin/people',
                        pinned: true),
                  ]),
                  ShellGroup(label: 'GroupB', items: [
                    ShellItem(
                        icon: Icons.settings_outlined,
                        label: 'Config',
                        route: '/admin/config'),
                  ]),
                ],
                child: child,
              ),
              routes: [
                GoRoute(
                    path: '/admin',
                    builder: (_, __) => const Text('page-home')),
                GoRoute(
                    path: '/admin/people',
                    builder: (_, __) => const Text('page-people')),
                GoRoute(
                    path: '/admin/people/:id',
                    builder: (_, __) => const Text('page-person')),
                GoRoute(
                    path: '/admin/config',
                    builder: (_, __) => const Text('page-config')),
                GoRoute(
                    path: '/admin/help',
                    builder: (_, __) => const Text('page-help')),
              ],
            ),
          ],
        );

    Future<void> pumpShell(
        WidgetTester tester, Size size, String initial) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(ProviderScope(
        child: MaterialApp.router(
          theme: AppTheme.light,
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          routerConfig: router(initial),
        ),
      ));
      await tester.pumpAndSettle();
    }

    testWidgets('wide: sidebar shows labelled groups and highlights the page',
        (tester) async {
      await pumpShell(tester, const Size(1300, 900), '/admin/people/7');
      expect(find.text('GroupA'), findsOneWidget);
      expect(find.text('GroupB'), findsOneWidget);
      expect(find.text('page-person'), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      final selected = tester
          .widgetList<Semantics>(find.byType(Semantics))
          .where((s) =>
              s.properties.selected == true && s.properties.label == 'People');
      expect(selected, isNotEmpty,
          reason: 'nested route keeps parent selected');
      expect(tester.takeException(), isNull);
    });

    testWidgets('medium: icon rail, no group labels', (tester) async {
      await pumpShell(tester, const Size(800, 700), '/admin');
      expect(find.text('GroupA'), findsNothing);
      expect(find.byType(NavigationBar), findsNothing);
      expect(find.byTooltip('People'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('phone: bottom bar with More opening the grouped list',
        (tester) async {
      await pumpShell(tester, const Size(390, 800), '/admin');
      expect(find.byType(NavigationBar), findsOneWidget);
      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();
      expect(find.text('GroupB'), findsOneWidget);
      expect(find.text('Config'), findsOneWidget);
      await tester.tap(find.text('Config'));
      await tester.pumpAndSettle();
      expect(find.text('page-config'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
