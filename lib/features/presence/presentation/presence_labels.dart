import 'package:intl/intl.dart';
import 'package:reception_workforce_scheduler/core/l10n/durations.dart';
import 'package:reception_workforce_scheduler/features/presence/domain/presence.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';

String presenceStateLabel(AppLocalizations l10n, PresenceState s) =>
    switch (s) {
      PresenceState.inside => l10n.prInside,
      PresenceState.outside => l10n.prOutside,
      PresenceState.notToday => l10n.prNotToday,
      PresenceState.locationOff => l10n.prLocationOff,
    };

String presenceClock(AppLocalizations l10n, DateTime t) =>
    DateFormat.jm(l10n.localeName).format(t);

/// «دخل 7:02 ص · خرج 3:10 م», or null when there is nothing for today.
String? presenceTimes(AppLocalizations l10n, Presence? p, DateTime now) {
  if (p == null || p.day != dayKey(now)) return null;
  final parts = [
    if (p.enteredAt != null) l10n.prEntered(presenceClock(l10n, p.enteredAt!)),
    if (p.leftAt != null) l10n.prLeft(presenceClock(l10n, p.leftAt!)),
  ];
  return parts.isEmpty ? null : parts.join(' · ');
}

/// «آخر تحديث من 25 د»: honest about how old the status is.
String presenceUpdated(AppLocalizations l10n, Presence p, DateTime now) {
  final ago = now.difference(p.lastSeenAt);
  if (ago < const Duration(minutes: 1)) return l10n.prUpdatedNow;
  if (p.day != dayKey(now)) {
    return l10n.prUpdatedOn(
        DateFormat.MMMd(l10n.localeName).add_jm().format(p.lastSeenAt));
  }
  return l10n.prUpdatedAgo(formatDuration(l10n, ago));
}

/// A Google Maps link for a recorded reading.
Uri mapsLink(double lat, double lng) =>
    Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng');
