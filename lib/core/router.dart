import 'package:go_router/go_router.dart';

import '../features/forest/forest_screen.dart';
import '../features/timer/focus_guard.dart';
import '../features/timer/focus_screen.dart';
import '../l10n/l10n.dart';
import 'shell.dart';
import 'widgets/placeholder_screen.dart';

abstract final class AppRoutes {
  static const focus = '/';
  static const forest = '/forest';
  static const stats = '/stats';
  static const profile = '/profile';
}

GoRoute _placeholder(String path, String Function(AppLocalizations) title) =>
    GoRoute(
      path: path,
      builder: (context, state) =>
          PlaceholderScreen(title: title(context.l10n)),
    );

GoRouter createRouter() => GoRouter(
  initialLocation: AppRoutes.focus,
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) =>
          FocusGuard(child: AppShell(shell: shell)),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.focus,
              builder: (context, state) => const FocusScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.forest,
              builder: (context, state) => const ForestScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [_placeholder(AppRoutes.stats, (l) => l.tabStats)],
        ),
        StatefulShellBranch(
          routes: [_placeholder(AppRoutes.profile, (l) => l.tabProfile)],
        ),
      ],
    ),
  ],
);
