import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';

/// "8 h", "7 h 30 m" (English) or "8 س"، "7 س 30 د" (Arabic). Never raw
/// English unit letters inside the Arabic interface.
String formatDuration(AppLocalizations l10n, Duration d) {
  final minutes = d.inMinutes.abs();
  final h = minutes ~/ 60;
  final m = minutes % 60;
  final sign = d.isNegative ? '-' : '';
  if (h == 0) return '$sign${l10n.durMinutes(m)}';
  if (m == 0) return '$sign${l10n.durHours(h)}';
  return '$sign${l10n.durHoursMinutes(h, m)}';
}

/// Hours as a number: 62 → "62 س" / "62 h"; 7.5 → "7.5 س".
String formatHours(AppLocalizations l10n, num hours) {
  final text = hours == hours.roundToDouble()
      ? hours.round().toString()
      : hours.toStringAsFixed(1);
  return l10n.durHoursText(text);
}
