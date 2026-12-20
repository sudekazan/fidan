import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import 'motion.dart';
import 'router.dart';
import 'settings/settings.dart';
import 'theme/app_theme.dart';

/// Uygulamanın kökü: tema, dil ve sayfa yönlendirmesi burada bağlanır.
class FidanApp extends ConsumerStatefulWidget {
  const FidanApp({super.key});

  @override
  ConsumerState<FidanApp> createState() => _FidanAppState();
}

class _FidanAppState extends ConsumerState<FidanApp> {
  late final GoRouter _router = createRouter(
    ref.read(sharedPreferencesProvider),
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: settings.themeMode,
      locale: settings.localeCode == null ? null : Locale(settings.localeCode!),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: _router,
      builder: (context, child) => MotionGate(child: child!),
    );
  }
}
