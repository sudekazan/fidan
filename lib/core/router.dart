import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/farm/farm_preview_screen.dart';
import '../features/farm/farm_screen.dart';
import '../features/account/account_screen.dart';
import '../features/coach/coach_screen.dart';
import '../features/profile/blocking_screen.dart';
import '../features/onboarding/onboarding.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/pro/paywall_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/profile/settings_screen.dart';
import '../features/profile/tags_screen.dart';
import '../features/stats/stats_screen.dart';
import '../features/timer/focus_guard.dart';
import '../features/timer/focus_screen.dart';
import 'shell.dart';

abstract final class AppRoutes {
  static const focus = '/';
  static const farm = '/farm';
  static const stats = '/stats';
  static const profile = '/profile';
  static const welcome = '/welcome';
  static const tags = '/profile/tags';
  static const settings = '/profile/settings';
  static const account = '/profile/account';
  static const pro = '/pro';
  static const coach = '/profile/coach';
  static const blocking = '/profile/blocking';

  /// Aynı ekran, odak sekmesinden açılınca: geri dönünce odak ekranı gelir.
  static const focusBlocking = '/blocking';
  static const farmPreview = '/farm-preview';
}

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
    GoRoute(
      path: AppRoutes.pro,
      pageBuilder: (context, state) =>
          const MaterialPage(fullscreenDialog: true, child: PaywallScreen()),
    ),
    GoRoute(
      path: AppRoutes.farmPreview,
      builder: (context, state) => const FarmPreviewScreen(),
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
              routes: [
                GoRoute(
                  path: 'blocking',
                  builder: (context, state) => const BlockingScreen(),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.farm,
              builder: (context, state) => const FarmScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.stats,
              builder: (context, state) => const StatsScreen(),
            ),
          ],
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
                GoRoute(
                  path: 'blocking',
                  builder: (context, state) => const BlockingScreen(),
                ),
                GoRoute(
                  path: 'coach',
                  builder: (context, state) => const CoachScreen(),
                ),
                GoRoute(
                  path: 'account',
                  builder: (context, state) => const AccountScreen(),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  ],
);
