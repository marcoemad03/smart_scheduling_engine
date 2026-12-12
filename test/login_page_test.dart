import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reception_workforce_scheduler/core/locale/locale_providers.dart';
import 'package:reception_workforce_scheduler/core/providers.dart';
import 'package:reception_workforce_scheduler/features/authentication/domain/entities/user.dart';
import 'package:reception_workforce_scheduler/features/authentication/domain/repositories/auth_repository.dart';
import 'package:reception_workforce_scheduler/features/authentication/presentation/pages/login_page.dart';
import 'package:reception_workforce_scheduler/features/authentication/presentation/viewmodels/auth_viewmodel.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';
import 'package:reception_workforce_scheduler/main.dart' show firebaseAvailable;
import 'package:shared_preferences/shared_preferences.dart';

class _SignedOut implements AuthRepository {
  @override
  UserDomain? getCurrentUser() => null;
  @override
  Stream<UserDomain?> authStateChanges() => const Stream.empty();
  @override
  Future<UserDomain> signIn(
          {required String email, required String password}) =>
      throw UnimplementedError();
  @override
  Future<void> signOut() async {}
}

class _App extends ConsumerWidget {
  const _App();
  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp(
        locale: ref.watch(localeControllerProvider),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const LoginPage(),
      );
}

void main() {
  testWidgets('shown errors follow a language switch', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repo = _SignedOut();
    firebaseAvailable = true;
    addTearDown(() => firebaseAvailable = false);

    await tester.pumpWidget(ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        initialLocaleCodeProvider.overrideWithValue('ar'),
        authViewModelProvider.overrideWith((ref) => AuthViewModel(
              signInUseCase: SignInUseCase(repo),
              signOutUseCase: SignOutUseCase(repo),
              getCurrentUserUseCase: GetCurrentUserUseCase(repo),
            )),
      ],
      child: const _App(),
    ));
    await tester.pumpAndSettle();

    final ar = lookupAppLocalizations(const Locale('ar'));
    final en = lookupAppLocalizations(const Locale('en'));

    await tester.tap(find.text(ar.signIn));
    await tester.pumpAndSettle();
    expect(find.text(ar.passwordRequired), findsOneWidget);

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text(en.passwordRequired), findsOneWidget);
    expect(find.text(ar.passwordRequired), findsNothing);
  });
}
