import 'package:flutter/material.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reception_workforce_scheduler/core/locale/locale_providers.dart';
import 'package:reception_workforce_scheduler/main.dart' show firebaseAvailable;

import '../core/theme/app_theme.dart';
import '../core/widgets/top_toast.dart';
import 'routes.dart';

class ReceptionSchedulerApp extends ConsumerWidget {
  const ReceptionSchedulerApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeControllerProvider);
    TopToast.overlay ??= () =>
        AppRoutes.router.routerDelegate.navigatorKey.currentState?.overlay;
    return MaterialApp.router(
      onGenerateTitle: (context) =>
          AppLocalizations.of(context)?.appName ?? 'Reception Scheduler',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: AppRoutes.router,
      debugShowCheckedModeBanner: false,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        if (!firebaseAvailable) {
          return Column(
            children: [
              Material(
                color: Colors.orange.shade100,
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(
                      children: [
                        Icon(Icons.warning_amber_rounded,
                            color: Colors.orange.shade800, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            AppLocalizations.of(context)!.firebaseOfflineBanner,
                            style: TextStyle(
                                color: Colors.orange.shade900, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(child: child ?? const SizedBox.shrink()),
            ],
          );
        }
        return child ?? const SizedBox.shrink();
      },
    );
  }
}
