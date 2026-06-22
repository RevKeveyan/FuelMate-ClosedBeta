import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'l10n/app_localizations.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/perf/perf_tracker.dart';
import 'core/notifications/fcm_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  PerfTracker.mark('app_start');
  runApp(const ProviderScope(child: FuelMateApp()));
}

class FuelMateApp extends ConsumerStatefulWidget {
  const FuelMateApp({super.key});

  @override
  ConsumerState<FuelMateApp> createState() => _FuelMateAppState();
}

class _FuelMateAppState extends ConsumerState<FuelMateApp> {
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

    return MaterialApp.router(
      title: 'FuelMate',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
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
