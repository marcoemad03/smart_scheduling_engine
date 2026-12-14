import 'package:flutter/material.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';

/// Maps known English error messages emitted by the auth repository to
/// localized strings. Returns null when the message is unknown.
String? _lookupAuthError(AppLocalizations l10n, String raw) {
  switch (raw) {
    case 'Wrong email or password. Please try again.':
      return l10n.authWrongEmailOrPassword;
    case 'That email address is not valid.':
      return l10n.authInvalidEmail;
    case 'This account has been disabled.':
      return l10n.authAccountDisabled;
    case 'Too many attempts. Please wait and try again.':
      return l10n.authTooManyAttempts;
    case 'Network error. Check your connection and try again.':
      return l10n.authNetworkError;
    case 'Email/password sign-in is not enabled for this Firebase project.':
      return l10n.authEmailSigninDisabled;
    case 'Sign-in failed. Check your email and password, then try again.':
      return l10n.authSigninFailedGeneric;
    default:
      return null;
  }
}

/// The localized text for a known error message, or null when the text is not a known message
/// (a raw platform error such as a bare "Error"): callers then show a
/// friendly general message instead of technical text.
String? localizeKnownErrorText(BuildContext context, String raw) {
  final l10n = AppLocalizations.of(context)!;
  for (final prefix in const [
    'AppException: ',
    'Exception: ',
    'Authentication failed: ',
  ]) {
    if (raw.startsWith(prefix)) raw = raw.substring(prefix.length);
  }
  return _lookupAuthError(l10n, raw);
}
