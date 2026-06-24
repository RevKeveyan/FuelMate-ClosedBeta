import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'l10n/app_localizations.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/locale_provider.dart';
import 'core/theme/theme_mode_provider.dart';
import 'core/perf/perf_tracker.dart';
import 'core/notifications/fcm_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  PerfTracker.mark('app_start');
  runApp(const ProviderScope(child: CarSpaceApp()));
}

class CarSpaceApp extends ConsumerStatefulWidget {
  const CarSpaceApp({super.key});

  @override
  ConsumerState<CarSpaceApp> createState() => _CarSpaceAppState();
}

class _CarSpaceAppState extends ConsumerState<CarSpaceApp> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      PerfTracker.complete('app_start');
      ref.read(fcmServiceProvider).initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    final themePreference = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);

    return MaterialApp.router(
      title: 'CarSpace',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themePreference.themeMode,
      locale: locale,
      routerConfig: router,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }
}
