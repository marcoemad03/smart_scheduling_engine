# Reception Workforce Scheduler

Flutter app (web, Android, Windows) for scheduling hospital reception staff:
weekly schedules, coverage against staffing requirements, leaves, shift
swaps, availability and attendance. Arabic (default, RTL) and English.

## Stack

- Flutter, Riverpod 2 (`StateNotifier`), `go_router`
- Firebase Auth + Cloud Firestore
- `flutter gen-l10n` (`lib/l10n/*.arb`, generated into `lib/l10n/`)

## Run

```bash
flutter pub get
flutter run -d chrome        # web
flutter run -d <android id>  # phone / emulator
flutter run -d windows       # desktop (see "Windows" below)
```

Build for release:

```bash
flutter build web --release
flutter build apk --release
```

Tests and analysis:

```bash
flutter test
dart analyze
```

## Firebase setup

1. Deploy the security rules: `firebase deploy --only firestore:rules,firestore:indexes`.
2. Create the first admin by hand: add a `users/{uid}` document with
   `role: "admin"`, `isActive: true`, `email`, `displayName`.
3. Employees are created from **Employees** in the admin console. That creates
   the login, the `employees/{id}` record (`authUid` = the login uid) and
   `users/{uid}.linkedEmployeeId`.

iOS is not configured yet: run `flutterfire configure` to generate iOS options
before building for iOS.

## Identity model

Everything employee-owned (schedule assignments, attendance, leaves, swaps,
availability, notifications) is keyed by **`Employee.id`**, never by the Firebase
auth uid. The signed-in user's employee id comes from
`linkedEmployeeIdProvider` (`lib/core/session_providers.dart`). Security rules
only accept the link when both `users/{uid}.linkedEmployeeId` and
`employees/{id}.authUid` agree. An admin session repairs missing links
automatically (`EmployeeAccountService.syncAccountLinks`).

## Scheduling engine (pure Dart, `features/schedules/domain/services`)

- `ScheduleGenerator`: greedy fill of staffing requirements.
- `ConflictDetector`: overlap, rest, weekly hours (+ overtime allowance),
  availability (one-off and recurring), leave, consecutive days, area rules.
- `CoverageCalculator`: guaranteed headcount per requirement window,
  including overnight windows.
- `AssistantEngine`: rule-based command interpreter (English commands).

A week is one document in `weeklySchedules` (id `year-month-day`) with an
embedded `assignments` array. Saves use optimistic concurrency on
`updatedAt`. "New version" archives the previous version under
`weeklySchedules/{id}/versions/v{n}`.

## Windows

The Windows Firestore client does not receive the auth token
(flutterfire#13212), so production rules reject every request there.
`firestore.rules.dev` opens the whole database and is **for local Windows
development only**; never deploy it. The C++ SDK is expected under
`firebase_sdk*/` (see `run.bat`); those folders are git-ignored.
