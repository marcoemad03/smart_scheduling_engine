import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:reception_workforce_scheduler/features/presence/data/presence_repository.dart';
import 'package:reception_workforce_scheduler/features/presence/domain/presence.dart';
import 'package:reception_workforce_scheduler/features/presence/presentation/presence_labels.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';

// A point in Cairo and readings around it.
const _place = HospitalPlace(lat: 30.0444, lng: 31.2357, radiusM: 150);
const _here = LocationFix(lat: 30.0444, lng: 31.2357, accuracyM: 10);
// ~1.1 km north.
const _away = LocationFix(lat: 30.0544, lng: 31.2357, accuracyM: 10);

Presence _next(Presence? prev, DateTime at, LocationFix? fix,
        [SightingKind kind = SightingKind.open]) =>
    nextPresence(
        employeeId: 'sara',
        previous: prev,
        at: at,
        place: _place,
        fix: fix,
        kind: kind);

void main() {
  group('distance and inside', () {
    test('haversine matches a known distance', () {
      // 0.01° of latitude is about 1112 m.
      final d = haversineMeters(30.0444, 31.2357, 30.0544, 31.2357);
      expect(d, closeTo(1112, 3));
      expect(haversineMeters(30, 31, 30, 31), 0);
    });

    test('a rough reading near the edge still counts as inside', () {
      expect(isInside(distanceM: 140, accuracyM: 5, radiusM: 150), isTrue);
      expect(isInside(distanceM: 200, accuracyM: 80, radiusM: 150), isTrue);
      expect(isInside(distanceM: 200, accuracyM: 20, radiusM: 150), isFalse);
    });

    test('the place reads its radius safely', () {
      expect(HospitalPlace.fromMap(null).isSet, isFalse);
      expect(HospitalPlace.fromMap({'lat': 30, 'lng': 31}).radiusM, 150);
      expect(
          HospitalPlace.fromMap({'lat': 30, 'lng': 31, 'radiusM': 1}).radiusM,
          HospitalPlace.minRadiusM);
    });
  });

  group('arrival and leaving', () {
    final day = DateTime(2026, 12, 14);
    DateTime at(int h, [int m = 0]) => day.add(Duration(hours: h, minutes: m));

    test('first inside reading is the arrival; first outside is leaving', () {
      var p = _next(null, at(6, 50), _away);
      expect(p.inside, isFalse);
      expect(p.enteredAt, isNull);
      expect(p.leftAt, isNull, reason: 'never inside yet, so not "left"');

      p = _next(p, at(7, 2), _here);
      expect(p.inside, isTrue);
      expect(p.enteredAt, at(7, 2));

      p = _next(p, at(11), _here);
      expect(p.enteredAt, at(7, 2), reason: 'arrival stays the first one');

      p = _next(p, at(15, 10), _away);
      expect(p.inside, isFalse);
      expect(p.leftAt, at(15, 10));

      p = _next(p, at(15, 40), _away);
      expect(p.leftAt, at(15, 10), reason: 'leaving stays the first one');
    });

    test('coming back clears leaving; check-out is leaving', () {
      var p = _next(null, at(7), _here);
      p = _next(p, at(12), _away);
      expect(p.leftAt, at(12));
      p = _next(p, at(12, 30), _here);
      expect(p.leftAt, isNull);

      p = _next(p, at(15), _here, SightingKind.checkOut);
      expect(p.leftAt, at(15));
      expect(p.inside, isFalse);
    });

    test('a new day starts fresh', () {
      final yesterday =
          _next(null, at(7).subtract(const Duration(days: 1)), _here);
      final p = _next(yesterday, at(6), _away);
      expect(p.enteredAt, isNull);
      expect(p.leftAt, isNull);
    });

    test('location off keeps the times and says so', () {
      var p = _next(null, at(7), _here);
      p = _next(p, at(9), null);
      expect(p.locationOff, isTrue);
      expect(p.enteredAt, at(7));
      expect(presenceState(p, at(9)), PresenceState.locationOff);
    });
  });

  group('admin list', () {
    final now = DateTime(2026, 12, 14, 12);
    Presence seen(String id, bool inside, int hour) => Presence(
        employeeId: id,
        day: dayKey(now),
        lastSeenAt: DateTime(2026, 12, 14, hour),
        inside: inside);

    final rows = [
      PresenceRow(
          employeeId: 'a', name: 'Omar', presence: seen('a', false, 11)),
      PresenceRow(employeeId: 'b', name: 'Sara', presence: seen('b', true, 8)),
      const PresenceRow(employeeId: 'c', name: 'Mona'),
      PresenceRow(
          employeeId: 'd', name: 'Karim', presence: seen('d', true, 10)),
    ];

    test('inside first, then the most recent reading', () {
      final out = arrangePresence(rows, now: now);
      expect(out.map((r) => r.name), ['Karim', 'Sara', 'Omar', 'Mona']);
    });

    test('filters and search', () {
      expect(
          arrangePresence(rows, now: now, filter: PresenceFilter.inside)
              .map((r) => r.name),
          ['Karim', 'Sara']);
      expect(
          arrangePresence(rows, now: now, filter: PresenceFilter.outside)
              .map((r) => r.name),
          ['Omar', 'Mona']);
      expect(arrangePresence(rows, now: now, query: 'sa').single.name, 'Sara');
      expect(
          countInside(rows.map((r) => r.presence).whereType<Presence>(), now),
          2);
    });

    test('yesterday counts as not opened today', () {
      final old = Presence(
          employeeId: 'x',
          day: dayKey(now.subtract(const Duration(days: 1))),
          lastSeenAt: now.subtract(const Duration(days: 1)),
          inside: true);
      expect(presenceState(old, now), PresenceState.notToday);
      expect(presenceState(null, now), PresenceState.notToday);
    });
  });

  testWidgets('labels read well in Arabic', (tester) async {
    DateFormat.useNativeDigitsByDefaultFor('ar', false); // as the app does
    late AppLocalizations l10n;
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('ar'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Builder(builder: (c) {
        l10n = AppLocalizations.of(c)!;
        return const SizedBox();
      }),
    ));
    final now = DateTime(2026, 12, 14, 15, 35);
    final p = Presence(
      employeeId: 's',
      day: dayKey(now),
      lastSeenAt: DateTime(2026, 12, 14, 15, 10),
      enteredAt: DateTime(2026, 12, 14, 7, 2),
      leftAt: DateTime(2026, 12, 14, 15, 10),
    );
    expect(presenceTimes(l10n, p, now), 'دخل 7:02 ص · خرج 3:10 م');
    expect(presenceUpdated(l10n, p, now), 'آخر تحديث من 25 د');
    expect(presenceStateLabel(l10n, PresenceState.inside), 'جوه');
    expect(presenceStateLabel(l10n, PresenceState.notToday),
        'مفتحش البرنامج النهارده');
    expect(mapsLink(30.5, 31.25).toString(),
        'https://www.google.com/maps/search/?api=1&query=30.5,31.25');
  });

  test('recording keeps state and writes a log line', () async {
    final db = FakeFirebaseFirestore();
    final repo = PresenceRepository(db);
    final t = DateTime.now();
    await repo.record(
        employeeId: 'sara',
        place: _place,
        fix: _here,
        kind: SightingKind.checkIn,
        at: t);
    final p = await repo.record(
        employeeId: 'sara',
        place: _place,
        fix: _away,
        kind: SightingKind.open,
        at: t.add(const Duration(minutes: 1)));
    expect(p.enteredAt, t);
    expect(p.leftAt, t.add(const Duration(minutes: 1)));
    final log = await repo.today('sara', t);
    expect(log.map((e) => e.kind), [SightingKind.checkIn, SightingKind.open]);
    expect(log.first.inside, isTrue);
  });
}
