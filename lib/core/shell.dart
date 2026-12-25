import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/timer/focus_controller.dart';
import 'audio/sound_director.dart';
import '../l10n/l10n.dart';
import 'theme/app_theme.dart';

/// Alt sekme çubuğu: Odak, Çiftlik, İstatistik, Profil.
/// Aktif odak seansı sırasında gizlenir.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final focusing = ref.watch(
      focusControllerProvider.select((s) => s.phase == FocusPhase.focusing),
    );
    return Scaffold(
      body: SoundDirector(onForestTab: shell.currentIndex == 1, child: shell),
      bottomNavigationBar: focusing
          ? null
          : DecoratedBox(
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: context.colors.line)),
              ),
              child: NavigationBar(
                selectedIndex: shell.currentIndex,
                onDestinationSelected: (i) =>
                    shell.goBranch(i, initialLocation: i == shell.currentIndex),
                destinations: [
                  NavigationDestination(
                    icon: const Icon(Icons.timer_outlined),
                    selectedIcon: const Icon(Icons.timer_rounded),
                    label: l10n.tabFocus,
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.agriculture_outlined),
                    selectedIcon: const Icon(Icons.agriculture_rounded),
                    label: l10n.tabFarm,
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.bar_chart_rounded),
                    label: l10n.tabStats,
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.person_outline_rounded),
                    selectedIcon: const Icon(Icons.person_rounded),
                    label: l10n.tabProfile,
                  ),
                ],
              ),
            ),
    );
  }
}
