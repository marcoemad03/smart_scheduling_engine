import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:reception_workforce_scheduler/core/error_reporter.dart';
import 'package:flutter/foundation.dart'
    show LicenseEntryWithLineBreaks, LicenseRegistry, kIsWeb;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/material.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reception_workforce_scheduler/app/app.dart';
import 'package:reception_workforce_scheduler/app/routes.dart' show AppRoutes;
import 'package:reception_workforce_scheduler/core/locale/locale_providers.dart';
import 'package:reception_workforce_scheduler/firebase_options.dart';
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
            home: Scaffold(
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 16),
                    Text(AppLocalizations.of(context)?.startingApp ??
                        'Starting Reception Scheduler…'),
                  ],
                ),
              ),
            ),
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
      final app = await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      firebaseAvailable = true;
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
