import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Sayfa yolları. Sekmeler (Odak, Orman, İstatistik, Profil) 2. aşamada eklenecek.
abstract final class AppRoutes {
  static const focus = '/';
}

final appRouter = GoRouter(
  initialLocation: AppRoutes.focus,
  routes: [
    GoRoute(
      path: AppRoutes.focus,
      builder: (context, state) => const Scaffold(),
    ),
  ],
);
