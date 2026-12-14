import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reception_workforce_scheduler/core/errors/exceptions.dart';
import 'package:reception_workforce_scheduler/core/l10n/error_localizer.dart';
import 'package:reception_workforce_scheduler/core/widgets/error_feedback.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';

void main() {
  testWidgets('sign-in errors are always plain Arabic, never raw text',
      (tester) async {
    late BuildContext ctx;
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('ar'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(builder: (c) {
        ctx = c;
        return const SizedBox();
      }),
    ));
    final l10n = AppLocalizations.of(ctx)!;

    String shown(Object error) =>
        localizeKnownErrorText(ctx, error.toString()) ??
        friendlyError(l10n, error);

    expect(shown(AppException('Wrong email or password. Please try again.')),
        l10n.authWrongEmailOrPassword);
    expect(
        shown(AppException(
            'Authentication failed: Network error. Check your connection and try again.')),
        l10n.authNetworkError);
    // A bare platform error from the web SDK.
    expect(shown(StateError('Error')), l10n.errUnknown);
    expect(shown(Exception('User not found')), l10n.errUnknown);
  });
}
