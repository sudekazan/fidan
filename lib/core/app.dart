import 'package:material_ui/material_ui.dart';

import 'router.dart';
import 'theme/app_theme.dart';

/// Uygulamanın kökü: tema, dil ve sayfa yönlendirmesi burada bağlanır.
class FidanApp extends StatelessWidget {
  const FidanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Fidan',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      // Tema seçimi (sistem/açık/koyu) ayarlar ekranıyla bağlanacak.
      themeMode: ThemeMode.system,
      routerConfig: appRouter,
    );
  }
}
