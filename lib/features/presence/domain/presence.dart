import 'dart:math' as math;

/// The hospital point and how far from it still counts as "inside".
/// Stored in `systemSettings/presence`.
class HospitalPlace {
  const HospitalPlace({this.lat, this.lng, this.radiusM = defaultRadiusM});

  static const defaultRadiusM = 150;
  static const minRadiusM = 30;
  static const maxRadiusM = 5000;

  final double? lat;
  final double? lng;
  final int radiusM;

  /// Presence is off until the admin sets the point.
  bool get isSet => lat != null && lng != null;

  factory HospitalPlace.fromMap(Map<String, dynamic>? d) {
    if (d == null) return const HospitalPlace();
    return HospitalPlace(
      lat: (d['lat'] as num?)?.toDouble(),
      lng: (d['lng'] as num?)?.toDouble(),
      radiusM: ((d['radiusM'] as num?)?.toInt() ?? defaultRadiusM)
          .clamp(minRadiusM, maxRadiusM),
    );
  }
}

/// Great-circle distance in meters between two points.
double haversineMeters(double lat1, double lng1, double lat2, double lng2) {
  const earth = 6371000.0;
  double rad(double d) => d * math.pi / 180;
  final dLat = rad(lat2 - lat1);
  final dLng = rad(lng2 - lng1);
  final a = math.pow(math.sin(dLat / 2), 2) +
      math.cos(rad(lat1)) *
          math.cos(rad(lat2)) *
          math.pow(math.sin(dLng / 2), 2);
  return 2 * earth * math.asin(math.min(1, math.sqrt(a)));
}

/// Inside when the reading could be within the radius: a phone that knows
/// its place only to ±80 m is not called "outside" for being 200 m away.
bool isInside(
        {required double distanceM,
        required double accuracyM,
        required int radiusM}) =>
    distanceM - accuracyM <= radiusM;

/// One position reading from the device.
class LocationFix {
  const LocationFix(
      {required this.lat, required this.lng, required this.accuracyM});
  final double lat;
  final double lng;
  final double accuracyM;
}

/// Why a reading was taken.
enum SightingKind { open, checkIn, checkOut }

String dayKey(DateTime t) =>
    '${t.year}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';

/// The last known presence of one employee: `presence/{employeeId}`.
class Presence {
  const Presence({
    required this.employeeId,
    required this.day,
    required this.lastSeenAt,
    this.inside = false,
    this.locationOff = false,
    this.lastLat,
    this.lastLng,
    this.accuracyM,
    this.enteredAt,
    this.leftAt,
  });

  final String employeeId;

  /// The day [enteredAt] and [leftAt] belong to (`yyyy-mm-dd`).
  final String day;
  final DateTime lastSeenAt;
  final bool inside;

  /// The app was opened but location was refused or not available.
  final bool locationOff;
  final double? lastLat;
  final double? lastLng;
  final double? accuracyM;

  /// First inside reading of [day].
  final DateTime? enteredAt;

  /// First outside reading after being inside, or the check-out time.
  final DateTime? leftAt;

  Map<String, dynamic> toMap() => {
        'employeeId': employeeId,
        'day': day,
        'lastSeenAt': lastSeenAt,
        'inside': inside,
        'locationOff': locationOff,
        'lastLat': lastLat,
        'lastLng': lastLng,
        'accuracy': accuracyM,
        'enteredAt': enteredAt,
        'leftAt': leftAt,
      };

  factory Presence.fromMap(String id, Map<String, dynamic> d) {
    DateTime? time(Object? v) => v == null ? null : (v as dynamic).toDate();
    return Presence(
      employeeId: d['employeeId'] as String? ?? id,
      day: d['day'] as String? ?? '',
      lastSeenAt: time(d['lastSeenAt']) ?? DateTime(2000),
      inside: d['inside'] as bool? ?? false,
      locationOff: d['locationOff'] as bool? ?? false,
      lastLat: (d['lastLat'] as num?)?.toDouble(),
      lastLng: (d['lastLng'] as num?)?.toDouble(),
      accuracyM: (d['accuracy'] as num?)?.toDouble(),
      enteredAt: time(d['enteredAt']),
      leftAt: time(d['leftAt']),
    );
  }
}

/// The presence after a new reading at [at]. [fix] null means location was
/// refused or not available: only "location off" and the time are kept.
Presence nextPresence({
  required String employeeId,
  required Presence? previous,
  required DateTime at,
  required HospitalPlace place,
  required LocationFix? fix,
  SightingKind kind = SightingKind.open,
}) {
  final today = dayKey(at);
  final sameDay = previous != null && previous.day == today;
  var entered = sameDay ? previous.enteredAt : null;
  var left = sameDay ? previous.leftAt : null;

  if (fix == null || !place.isSet) {
    if (kind == SightingKind.checkOut && entered != null) left ??= at;
    return Presence(
      employeeId: employeeId,
      day: today,
      lastSeenAt: at,
      locationOff: fix == null,
      inside:
          kind == SightingKind.checkOut ? false : (sameDay && previous.inside),
      enteredAt: entered,
      leftAt: left,
    );
  }

  final distance = haversineMeters(place.lat!, place.lng!, fix.lat, fix.lng);
  var inside = isInside(
      distanceM: distance, accuracyM: fix.accuracyM, radiusM: place.radiusM);

  if (kind == SightingKind.checkOut) {
    // Pressing «انصراف» is leaving, wherever the phone is.
    left = at;
    inside = false;
  } else if (inside) {
    entered ??= at;
    left = null; // came back
  } else if (entered != null) {
    left ??= at;
  }

  return Presence(
    employeeId: employeeId,
    day: today,
    lastSeenAt: at,
    inside: inside,
    lastLat: fix.lat,
    lastLng: fix.lng,
    accuracyM: fix.accuracyM,
    enteredAt: entered,
    leftAt: left,
  );
}

/// What the admin sees for one employee.
enum PresenceState { inside, outside, notToday, locationOff }

PresenceState presenceState(Presence? p, DateTime now) {
  if (p == null || p.day != dayKey(now)) return PresenceState.notToday;
  if (p.locationOff) return PresenceState.locationOff;
  return p.inside ? PresenceState.inside : PresenceState.outside;
}

enum PresenceFilter { all, inside, outside }

/// One row of «مين في المستشفى».
class PresenceRow {
  const PresenceRow(
      {required this.employeeId, required this.name, this.presence});
  final String employeeId;
  final String name;
  final Presence? presence;
}

/// Filters by state and name, then: inside first, then the most recent
/// reading, then by name.
List<PresenceRow> arrangePresence(
  List<PresenceRow> rows, {
  required DateTime now,
  PresenceFilter filter = PresenceFilter.all,
  String query = '',
}) {
  final q = query.trim().toLowerCase();
  bool keep(PresenceRow r) {
    final inside = presenceState(r.presence, now) == PresenceState.inside;
    if (filter == PresenceFilter.inside && !inside) return false;
    if (filter == PresenceFilter.outside && inside) return false;
    return q.isEmpty || r.name.toLowerCase().contains(q);
  }

  final out = rows.where(keep).toList();
  int rank(PresenceRow r) =>
      presenceState(r.presence, now) == PresenceState.inside ? 0 : 1;
  out.sort((a, b) {
    final byState = rank(a).compareTo(rank(b));
    if (byState != 0) return byState;
    final ta = a.presence?.lastSeenAt ?? DateTime(2000);
    final tb = b.presence?.lastSeenAt ?? DateTime(2000);
    final byTime = tb.compareTo(ta);
    if (byTime != 0) return byTime;
    return a.name.compareTo(b.name);
  });
  return out;
}

/// How many employees were last seen inside today.
int countInside(Iterable<Presence> all, DateTime now) =>
    all.where((p) => presenceState(p, now) == PresenceState.inside).length;
