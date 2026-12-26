import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/timer/focus_controller.dart';
import '../l10n/l10n.dart';
import 'audio/sound_director.dart';
import 'layout.dart';
import 'theme/app_spacing.dart';
import 'theme/app_theme.dart';
import 'theme/app_typography.dart';

/// Sekmeler: Odak, Çiftlik, İstatistik, Profil. Telefonda altta, iPad'de
/// solda durur. Aktif odak seansı sırasında gizlenir.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  void _open(int i) =>
      shell.goBranch(i, initialLocation: i == shell.currentIndex);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final line = BorderSide(color: context.colors.line);
    final focusing = ref.watch(
      focusControllerProvider.select((s) => s.phase == FocusPhase.focusing),
    );
    final rail = context.usesRail;
    final tabs = [
      (Icons.timer_outlined, Icons.timer_rounded, l10n.tabFocus),
      (Icons.agriculture_outlined, Icons.agriculture_rounded, l10n.tabFarm),
      (Icons.bar_chart_rounded, Icons.bar_chart_rounded, l10n.tabStats),
      (Icons.person_outline_rounded, Icons.person_rounded, l10n.tabProfile),
    ];
    return Scaffold(
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (rail && !focusing)
            DecoratedBox(
              decoration: BoxDecoration(
                color: context.colors.surface,
                border: Border(right: line),
              ),
              child: SafeArea(
                right: false,
                child: _Rail(
                  tabs: tabs,
                  selected: shell.currentIndex,
                  onTap: _open,
                ),
              ),
            ),
          // Çubuk gelip gidince sekmelerin durumu korunsun diye anahtarlı.
          Expanded(
            key: const ValueKey('page'),
            child: MediaQuery.removePadding(
              context: context,
              removeLeft: rail && !focusing,
              child: SoundDirector(
                onFarmTab: shell.currentIndex == 1,
                child: shell,
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: focusing || rail
          ? null
          : DecoratedBox(
              decoration: BoxDecoration(border: Border(top: line)),
              child: NavigationBar(
                selectedIndex: shell.currentIndex,
                onDestinationSelected: _open,
                destinations: [
                  for (final (icon, selected, label) in tabs)
                    NavigationDestination(
                      icon: Icon(icon),
                      selectedIcon: Icon(selected),
                      label: label,
                    ),
                ],
              ),
            ),
    );
  }
}

/// Sol kenar çubuğu: seçili sekmenin zemini açık yeşildir (EK D 9).
class _Rail extends StatelessWidget {
  const _Rail({
    required this.tabs,
    required this.selected,
    required this.onTap,
  });

  final List<(IconData, IconData, String)> tabs;
  final int selected;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox(
      width: railWidth,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.s),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.xs,
          children: [
            if (context.isTablet)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.l),
                child: ExcludeSemantics(
                  child: Icon(Icons.eco_rounded, size: 36, color: c.primary),
                ),
              ),
            for (final (i, (icon, active, label)) in tabs.indexed)
              Semantics(
                button: true,
                selected: i == selected,
                child: Material(
                  color: i == selected ? c.scene : c.surface,
                  borderRadius: BorderRadius.circular(AppRadius.button),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => onTap(i),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                        vertical: AppSpacing.m,
                      ),
                      child: Column(
                        spacing: AppSpacing.xs,
                        children: [
                          Icon(
                            i == selected ? active : icon,
                            color: i == selected ? c.primary : c.textSecondary,
                          ),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              label,
                              maxLines: 1,
                              style: AppTypography.small.copyWith(
                                color: i == selected
                                    ? c.primary
                                    : c.textSecondary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
