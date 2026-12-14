import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:reception_workforce_scheduler/core/error_reporter.dart';
import 'package:flutter/foundation.dart'
    show LicenseEntryWithLineBreaks, LicenseRegistry, kIsWeb;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/material.dart';
import 'package:reception_workforce_scheduler/core/theme/app_theme.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reception_workforce_scheduler/app/app.dart';
import 'package:reception_workforce_scheduler/app/routes.dart' show AppRoutes;
import 'package:reception_workforce_scheduler/core/locale/locale_providers.dart';
import 'package:reception_workforce_scheduler/core/firebase_target.dart';
import 'package:shared_preferences/shared_preferences.dart';

bool firebaseAvailable = false;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // The start-up screen shown while Firebase loads resets the address, so
  // keep the page that was opened (a bookmark or a notification link).
  if (kIsWeb) {
    final first = WidgetsBinding.instance.platformDispatcher.defaultRouteName;
    AppRoutes.rememberStartPage(first != '/' ? first : Uri.base.fragment);
  }
  LicenseRegistry.addLicense(() async* {
    final text = await rootBundle.loadString('assets/fonts/Cairo-OFL.txt');
    yield LicenseEntryWithLineBreaks(['Cairo font'], text);
  });
  final prefs = await SharedPreferences.getInstance();
  final savedLocaleCode = prefs.getString(kAppLocalePrefKey) ?? 'ar';
  runApp(_BootstrapApp(
    prefs: prefs,
    initialLocaleCode: savedLocaleCode,
  ));
}

class _BootstrapApp extends StatelessWidget {
  const _BootstrapApp({
    required this.prefs,
    required this.initialLocaleCode,
  });

  final SharedPreferences prefs;
  final String initialLocaleCode;

  @override
  Widget build(BuildContext context) {
    final initialLocale = Locale(initialLocaleCode);
    return FutureBuilder<FirebaseApp?>(
      future: _firebaseReady,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return _BootstrapMaterialApp(
            locale: initialLocale,
            home: const _StartScreen(),
          );
        }
        return ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            initialLocaleCodeProvider.overrideWithValue(initialLocaleCode),
          ],
          child: const ReceptionSchedulerApp(),
        );
      },
    );
  }

  // Started once: building again must not start Firebase again.
  static final Future<FirebaseApp?> _firebaseReady = _initFirebase();

  static Future<FirebaseApp?> _initFirebase() async {
    try {
      final app = await Firebase.initializeApp(options: appFirebaseOptions);
      firebaseAvailable = true;
      if (useFirebaseEmulator) {
        // Test builds only: a private copy of the database on this computer
        // (see lib/core/firebase_target.dart and tools/e2e/).
        await FirebaseAuth.instance.useAuthEmulator('127.0.0.1', 9099);
        FirebaseFirestore.instance.useFirestoreEmulator('127.0.0.1', 8080);
      } else {
        // Keep data on the device between visits: listeners resumed within 30
        // minutes are billed only for what changed (web is memory-only by default).
        FirebaseFirestore.instance.settings = const Settings(
          persistenceEnabled: true,
          cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
        );
      }
      ErrorReporter(FirebaseFirestore.instance).install();
      return app;
    } catch (e) {
      debugPrint('Firebase init failed (app will run without Firebase): $e');
      firebaseAvailable = false;
      return null;
    }
  }
}

class _BootstrapMaterialApp extends StatelessWidget {
  const _BootstrapMaterialApp({required this.locale, required this.home});

  final Locale locale;
  final Widget home;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: locale,
      // Same look as the page's own loading screen and the app itself.
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.light,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: home,
    );
  }
}

/// Shown while Firebase starts: the same logo, spinner and words as the
/// page's loading screen, so the hand-over is not visible.
class _StartScreen extends StatelessWidget {
  const _StartScreen();

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)?.startingApp ?? '';
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.asset('assets/images/logo.jpg',
                  width: 88, height: 88, fit: BoxFit.cover),
            ),
            const SizedBox(height: 20),
            const SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(strokeWidth: 3)),
            const SizedBox(height: 20),
            Text(text, style: TextStyle(color: scheme.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }
}
