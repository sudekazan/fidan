import 'package:material_ui/material_ui.dart';

import 'router.dart';

/// Uygulamanın kökü: tema, dil ve sayfa yönlendirmesi burada bağlanır.
class FidanApp extends StatelessWidget {
  const FidanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Fidan',
      debugShowCheckedModeBanner: false,
      routerConfig: appRouter,
    );
  }
}
