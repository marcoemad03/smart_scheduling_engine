import 'package:reception_workforce_scheduler/core/live_reads.dart';
import 'package:reception_workforce_scheduler/core/session_providers.dart';
import 'dart:async';

import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';
import 'package:reception_workforce_scheduler/features/setup/presentation/setup_wizard_page.dart';
import 'package:reception_workforce_scheduler/features/insights/presentation/insights_page.dart';
import 'package:reception_workforce_scheduler/features/audit/presentation/audit_page.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/pages/employee_reports_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:reception_workforce_scheduler/features/notifications/data/push_service.dart';
import 'package:reception_workforce_scheduler/features/notifications/presentation/widgets/push_prompt.dart';
import 'package:go_router/go_router.dart';
import 'package:reception_workforce_scheduler/features/presence/presentation/presence_tracker.dart';
import 'package:reception_workforce_scheduler/features/presence/presentation/who_is_in_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:reception_workforce_scheduler/main.dart' show firebaseAvailable;
import 'package:reception_workforce_scheduler/app/app_shell.dart';
import 'package:reception_workforce_scheduler/features/employees/domain/services/employee_account_service.dart';
import 'package:reception_workforce_scheduler/features/notifications/presentation/providers/notification_providers.dart';
import 'package:reception_workforce_scheduler/features/notifications/presentation/live_alerts.dart';
import 'package:reception_workforce_scheduler/features/notifications/data/local_notify.dart';

import '../features/authentication/presentation/pages/login_page.dart';
import '../features/dashboard/presentation/pages/admin_dashboard_page.dart';
import '../features/dashboard/presentation/pages/employee_dashboard_page.dart';
import '../features/areas/presentation/pages/area_management_page.dart';
import '../features/staffing/presentation/pages/staffing_requirements_page.dart';
import '../features/settings/presentation/pages/system_settings_page.dart';
import '../features/availability/presentation/pages/availability_page.dart';
import '../features/schedules/presentation/pages/weekly_scheduler_page.dart';
import '../features/schedules/presentation/pages/schedule_builder_page.dart';
import '../features/schedules/presentation/pages/ai_assistant_page.dart';
import '../features/schedules/presentation/pages/employee_weekly_schedule_page.dart';
import '../features/shifts/presentation/pages/shift_template_page.dart';
import '../features/leaves/presentation/pages/my_leaves_page.dart';
import '../features/leaves/presentation/pages/admin_leave_requests_page.dart';
import '../features/swaps/presentation/pages/my_swaps_page.dart';
import '../features/swaps/presentation/pages/admin_swap_requests_page.dart';
import '../features/notifications/presentation/pages/notifications_page.dart';
import '../features/attendance/presentation/pages/my_attendance_page.dart';
import '../features/attendance/presentation/pages/admin_attendance_page.dart';
import '../features/employees/presentation/pages/employee_details_page.dart';
import '../features/employees/presentation/pages/employee_list_page.dart';
import '../features/employees/presentation/pages/employee_profile_page.dart';
import '../features/help/help_content.dart';
import '../features/help/help_page.dart';

class AppRoutes {
  static final _authNotifier = AuthRoleNotifier();

  /// Sign-in and role state, for screens that wait on it (the login page).
  static AuthRoleNotifier get auth => _authNotifier;
  static String? _lastPath;

  /// The page asked for before the role was known (e.g. a bookmark).
  static String? _wantedPath;

  /// Called once at start-up with the address the app was opened on.
  static void rememberStartPage(String route) {
    if (route.startsWith('/') && route != '/' && route != '/login') {
      _wantedPath = route;
    }
  }

  /// Leaves the login page with a real navigation once the signed-in
  /// person's role is known, so the address bar and tab follow (F12). A
  /// redirect on refresh alone can leave the browser showing #/login.
  static void leaveLoginIfReady() {
    if (!firebaseAvailable) return;
    try {
      final here = router.routerDelegate.currentConfiguration.uri.path;
      if (here != '/login') return;
      if (FirebaseAuth.instance.currentUser == null) return;
      final role = _authNotifier.role;
      if (role == null) return;
      final wanted = _wantedPath ?? _lastPath;
      router.go(wanted != null && _allowed(role, wanted)
          ? wanted
          : (role == 'employee' ? '/employee' : '/admin'));
    } catch (_) {}
  }

  static bool _watchingLogin = false;
  static void _watchLogin() {
    if (_watchingLogin) return;
    _watchingLogin = true;
    _authNotifier.addListener(() => scheduleMicrotask(leaveLoginIfReady));
  }

  static final router = GoRouter(
    initialLocation: '/login',
    refreshListenable: firebaseAvailable ? _authNotifier : null,
    redirect: (context, state) {
      if (!firebaseAvailable) return null;
      _watchLogin();

      try {
        final loggedIn = FirebaseAuth.instance.currentUser != null;
        final path = state.uri.path;
        final role = _authNotifier.role;

        if (!loggedIn) {
          _lastPath = null;
          if (path == '/login') return null;
          // On a fresh open the saved sign-in is restored a moment later;
          // remember the page so the user lands back on it.
          if (path != '/') _wantedPath = state.uri.toString();
          return '/login';
        }
        if (path == '/login') {
          // Signed in but the role is still loading: wait here. Going on to
          // /admin now would bounce straight back and loop.
          if (role == null) return null;
          // The login page may ask again after the user has already moved
          // on, so fall back to where they went.
          final wanted = _wantedPath ?? _lastPath;
          if (wanted != null && _allowed(role, wanted)) return wanted;
          return role == 'employee' ? '/employee' : '/admin';
        }
        if (role == 'employee' && path.startsWith('/admin')) {
          return '/employee';
        }
        // Admins and supervisors work in the admin area; a saved link or a
        // notification pointing at the employee pages must not strand them
        // there with no way back.
        if (role != null &&
            role != 'employee' &&
            path.startsWith('/employee')) {
          return '/admin';
        }
        if (role == 'supervisor' && !supervisorMayOpen(path)) {
          return '/admin';
        }
        if (role == null && path.startsWith('/admin')) {
          // Remember the page so the user lands on it once the role loads.
          if (_lastPath == null) _wantedPath = state.uri.toString();
          return _lastPath ?? '/login';
        }
        _lastPath = path;
        _wantedPath = null;
        return null;
      } catch (_) {
        return null;
      }
    },
    routes: [
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginPage(),
      ),
      ShellRoute(
        builder: (context, state, child) => AdminDashboardShell(child: child),
        routes: [
          GoRoute(
              path: '/admin',
              name: 'admin',
              builder: (context, state) => const AdminDashboardPage()),
          GoRoute(
              path: '/admin/employees',
              name: 'employees',
              builder: (context, state) => const EmployeeListPage()),
          GoRoute(
              path: '/admin/employees/:id',
              name: 'employeeDetails',
              builder: (context, state) => EmployeeDetailsPage(
                  employeeId: state.pathParameters['id'] ?? '')),
          GoRoute(
              path: '/admin/insights',
              name: 'insights',
              builder: (context, state) => const InsightsPage()),
          GoRoute(
              path: '/admin/audit',
              name: 'audit',
              builder: (context, state) => const AuditPage()),
          GoRoute(
              path: '/admin/setup',
              name: 'setup',
              builder: (context, state) => const SetupWizardPage()),
          GoRoute(
              path: '/admin/areas',
              name: 'areas',
              builder: (context, state) => const AreaManagementPage()),
          GoRoute(
              path: '/admin/shifts',
              name: 'shifts',
              builder: (context, state) => const ShiftTemplatePage()),
          GoRoute(
              path: '/admin/staffing',
              name: 'staffing',
              builder: (context, state) => const StaffingRequirementsPage()),
          GoRoute(
              path: '/admin/schedules',
              name: 'schedules',
              builder: (context, state) => const WeeklySchedulerPage()),
          GoRoute(
              path: '/admin/schedule-report',
              name: 'scheduleReport',
              builder: (context, state) => const EmployeeReportsPage()),
          GoRoute(
              path: '/admin/builder',
              name: 'builder',
              builder: (context, state) => const ScheduleBuilderPage()),
          GoRoute(
              path: '/admin/assistant',
              name: 'assistant',
              builder: (context, state) => const AiAssistantPage()),
          GoRoute(
              path: '/admin/leaves',
              name: 'leaves',
              builder: (context, state) => const AdminLeaveRequestsPage()),
          GoRoute(
              path: '/admin/swaps',
              name: 'swaps',
              builder: (context, state) => const AdminSwapRequestsPage()),
          GoRoute(
              path: '/admin/attendance',
              name: 'attendance',
              builder: (context, state) => const AdminAttendancePage()),
          GoRoute(
              path: '/admin/presence',
              name: 'presence',
              builder: (context, state) => const WhoIsInPage()),
          GoRoute(
              path: '/admin/settings',
              name: 'settings',
              builder: (context, state) => const SystemSettingsPage()),
          GoRoute(
              path: '/admin/help',
              name: 'adminHelp',
              builder: (context, state) =>
                  const HelpPage(audience: HelpAudience.admin)),
        ],
      ),
      ShellRoute(
        builder: (context, state, child) =>
            EmployeeDashboardShell(child: child),
        routes: [
          GoRoute(
              path: '/employee',
              name: 'employee',
              builder: (context, state) => const EmployeeDashboardPage()),
          GoRoute(
              path: '/employee/schedule',
              name: 'my_schedule',
              builder: (context, state) => EmployeeWeeklySchedulePage(
                  initialWeek: DateTime.tryParse(
                      state.uri.queryParameters['week'] ?? ''))),
          GoRoute(
              path: '/employee/availability',
              name: 'availability',
              builder: (context, state) => const AvailabilityPage()),
          GoRoute(
              path: '/employee/leaves',
              name: 'my_leaves',
              builder: (context, state) => const MyLeavesPage()),
          GoRoute(
              path: '/employee/swaps',
              name: 'my_swaps',
              builder: (context, state) => const MySwapsPage()),
          GoRoute(
              path: '/employee/attendance',
              name: 'my_attendance',
              builder: (context, state) => const MyAttendancePage()),
          GoRoute(
              path: '/employee/notifications',
              name: 'notifications',
              builder: (context, state) => const NotificationsPage()),
          GoRoute(
              path: '/employee/profile',
              name: 'my_profile',
              builder: (context, state) => const EmployeeProfilePage()),
          GoRoute(
              path: '/employee/help',
              name: 'employeeHelp',
              builder: (context, state) =>
                  const HelpPage(audience: HelpAudience.employee)),
        ],
      ),
    ],
  );
}

/// Whether [role] may land on [path] after signing in.
bool _allowed(String role, String path) => role == 'employee'
    ? !path.startsWith('/admin')
    : !path.startsWith('/employee');

class AuthRoleNotifier extends ChangeNotifier {
  String? role;
  bool _firstEvent = false;

  /// True while a saved sign-in is still being restored or the signed-in
  /// person's role is still loading. The login form is not shown meanwhile.
  bool get settling {
    if (!firebaseAvailable || _gaveUp) return false;
    if (!_firstEvent) return true;
    try {
      return FirebaseAuth.instance.currentUser != null && role == null;
    } catch (_) {
      return false;
    }
  }

  /// Set when restoring takes too long, so the login form shows after all.
  bool _gaveUp = false;
  Timer? _giveUpTimer;

  static String _cacheKey(String uid) => 'role_cache_$uid';
  bool _disposed = false;
  StreamSubscription? _authSub;
  StreamSubscription? _roleSub;

  AuthRoleNotifier() {
    if (!firebaseAvailable) return;
    try {
      _authSub = FirebaseAuth.instance.authStateChanges().listen((user) async {
        if (_disposed) return;
        _firstEvent = true;
        await _roleSub?.cancel();
        _roleSub = null;
        role = null;
        if (user == null) {
          LiveReads.reset(); // the next user must not see this one's data
          notifyListeners();
        }
        if (user != null) {
          // The role seen last time on this device lets the app go straight
          // on; Firestore confirms (or corrects) it a moment later. Real
          // access is still enforced by the database rules.
          SharedPreferences? prefs;
          try {
            prefs = await SharedPreferences.getInstance();
            final cached = prefs.getString(_cacheKey(user.uid));
            if (cached != null && !_disposed) {
              role = cached;
              notifyListeners();
            }
          } catch (_) {}
          try {
            _roleSub = FirebaseFirestore.instance
                .collection('users')
                .doc(user.uid)
                .snapshots()
                .listen((doc) {
              if (_disposed) return;
              final newRole = normalizeRole(doc.data()?['role']);
              if (newRole != null) {
                prefs?.setString(_cacheKey(user.uid), newRole);
              }
              if (newRole != null && newRole != role) {
                role = newRole;
                notifyListeners();
              }
            });
            final doc = await FirebaseFirestore.instance
                .collection('users')
                .doc(user.uid)
                .get();
            role = normalizeRole(doc.data()?['role']) ?? role;
          } catch (_) {
            // Offline or unreadable: keep what the cache or the live
            // listener already said; only fall back when there is nothing.
            role ??= 'employee';
          }
        }
        notifyListeners();
      });
      // Never leave someone on the waiting screen: after a while show the
      // login form anyway.
      _giveUpTimer = Timer(const Duration(seconds: 10), () {
        if (_disposed || !settling) return;
        _gaveUp = true;
        notifyListeners();
      });
    } catch (_) {
      // Sign-in could not start: nothing to wait for.
      _firstEvent = true;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _giveUpTimer?.cancel();
    _authSub?.cancel();
    _roleSub?.cancel();
    super.dispose();
  }
}

class AdminDashboardShell extends ConsumerWidget {
  final Widget child;
  const AdminDashboardShell({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final supervisor =
        ref.watch(currentRoleProvider).valueOrNull == 'supervisor';
    // Repairs users/{uid}.linkedEmployeeId for existing accounts, once.
    if (!supervisor) ref.watch(accountLinksSyncProvider);
    final groups = [
      ShellGroup(label: l10n.groupOverview, items: [
        ShellItem(
            icon: Icons.dashboard_outlined,
            label: l10n.navDashboard,
            route: '/admin',
            pinned: true),
      ]),
      ShellGroup(label: l10n.groupScheduling, items: [
        ShellItem(
            icon: Icons.calendar_month_outlined,
            label: l10n.navSchedules,
            route: '/admin/schedules',
            pinned: true,
            alsoRoutes: const ['/admin/builder', '/admin/schedule-report']),
        ShellItem(
            icon: Icons.smart_toy_outlined,
            label: l10n.navAiAssistant,
            route: '/admin/assistant'),
      ]),
      ShellGroup(label: l10n.groupTeam, items: [
        ShellItem(
            icon: Icons.people_outline,
            label: l10n.navEmployees,
            route: '/admin/employees',
            pinned: true),
        ShellItem(
            icon: Icons.local_hospital_outlined,
            label: l10n.navWhoIsIn,
            route: '/admin/presence'),
        ShellItem(
            icon: Icons.check_circle_outline,
            label: l10n.navAttendance,
            route: '/admin/attendance'),
        ShellItem(
            icon: Icons.balance,
            label: l10n.navInsights,
            route: '/admin/insights'),
      ]),
      ShellGroup(label: l10n.groupRequests, items: [
        ShellItem(
            icon: Icons.event_available_outlined,
            label: l10n.navLeaves,
            route: '/admin/leaves',
            pinned: true),
        ShellItem(
            icon: Icons.swap_horiz_outlined,
            label: l10n.navSwaps,
            route: '/admin/swaps'),
      ]),
      ShellGroup(label: l10n.groupSetup, items: [
        ShellItem(
            icon: Icons.room_outlined,
            label: l10n.navAreas,
            route: '/admin/areas'),
        ShellItem(
            icon: Icons.schedule_outlined,
            label: l10n.navShifts,
            route: '/admin/shifts'),
        ShellItem(
            icon: Icons.badge_outlined,
            label: l10n.navStaffing,
            route: '/admin/staffing'),
        ShellItem(
            icon: Icons.settings_outlined,
            label: l10n.navSettings,
            route: '/admin/settings'),
        ShellItem(
            icon: Icons.history, label: l10n.navAudit, route: '/admin/audit'),
      ]),
    ];
    return AppShell(
      helpRoute: '/admin/help',
      groups: [
        for (final g in groups)
          if (!supervisor)
            g
          else if (g.items.any((i) => supervisorMayOpen(i.route)))
            ShellGroup(label: g.label, items: [
              for (final i in g.items)
                if (supervisorMayOpen(i.route)) i
            ]),
      ],
      child: child,
    );
  }
}

class EmployeeDashboardShell extends ConsumerWidget {
  final Widget child;
  const EmployeeDashboardShell({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final unread = ref.watch(unreadNotificationCountProvider);
    ref.watch(pushTokenSyncProvider);
    // While the app is open, news shows on the device at once; the push
    // sender (tagged with the same id) only covers devices where it is closed.
    ref.listen(myNotificationsProvider, (prev, next) {
      final now = next.valueOrNull;
      if (now == null) return;
      for (final n
          in freshNotifications(prev?.valueOrNull, now, DateTime.now())) {
        final text = describeNotification(l10n, n);
        unawaited(showLocalNotification(text.title, text.body, tag: n.id));
      }
    });
    return AppShell(
      helpRoute: '/employee/help',
      groups: [
        ShellGroup(label: l10n.groupMySchedule, items: [
          ShellItem(
              icon: Icons.home_outlined,
              label: l10n.navDashboard,
              route: '/employee',
              pinned: true),
          ShellItem(
              icon: Icons.calendar_month_outlined,
              label: l10n.navMySchedule,
              route: '/employee/schedule',
              pinned: true),
          ShellItem(
              icon: Icons.fact_check_outlined,
              label: l10n.navAttendance,
              route: '/employee/attendance',
              pinned: true),
        ]),
        ShellGroup(label: l10n.groupMyRequests, items: [
          ShellItem(
              icon: Icons.event_available_outlined,
              label: l10n.navLeaves,
              route: '/employee/leaves'),
          ShellItem(
              icon: Icons.swap_horiz_outlined,
              label: l10n.navSwaps,
              route: '/employee/swaps'),
          ShellItem(
              icon: Icons.access_time_outlined,
              label: l10n.navAvailability,
              route: '/employee/availability'),
        ]),
        ShellGroup(label: l10n.groupMyAccount, items: [
          ShellItem(
              icon: Icons.notifications_outlined,
              label: l10n.navNotifications,
              route: '/employee/notifications',
              badge: unread,
              pinned: true),
          ShellItem(
              icon: Icons.person_outline,
              label: l10n.myProfile,
              route: '/employee/profile'),
        ]),
      ],
      child: PushPrompt(child: PresenceTracker(child: child)),
    );
  }
}
