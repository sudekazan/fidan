import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/forest/forest_screen.dart';
import '../features/onboarding/onboarding.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/profile/settings_screen.dart';
import '../features/profile/tags_screen.dart';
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
  static const welcome = '/welcome';
  static const tags = '/profile/tags';
  static const settings = '/profile/settings';
}

GoRoute _placeholder(String path, String Function(AppLocalizations) title) =>
    GoRoute(
      path: path,
      builder: (context, state) =>
          PlaceholderScreen(title: title(context.l10n)),
    );

GoRouter createRouter(SharedPreferences prefs) => GoRouter(
  initialLocation: AppRoutes.focus,
  // İlk açılışta önce tanıtım; bittikten sonra bir daha gösterilmez.
  redirect: (context, state) {
    final atWelcome = state.matchedLocation == AppRoutes.welcome;
    final done = onboardingDone(prefs);
    if (!done && !atWelcome) return AppRoutes.welcome;
    if (done && atWelcome) return AppRoutes.focus;
    return null;
  },
  routes: [
    GoRoute(
      path: AppRoutes.welcome,
      builder: (context, state) => const OnboardingScreen(),
    ),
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
          routes: [
            GoRoute(
              path: AppRoutes.profile,
              builder: (context, state) => const ProfileScreen(),
              routes: [
                GoRoute(
                  path: 'tags',
                  builder: (context, state) => const TagsScreen(),
                ),
                GoRoute(
                  path: 'settings',
                  builder: (context, state) => const SettingsScreen(),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  ],
);
