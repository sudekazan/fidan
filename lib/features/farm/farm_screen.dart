import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router.dart';
import '../../core/rules/game_rules.dart';
import '../../core/settings/settings.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../data/repositories/farm_repository.dart';
import '../../data/repositories/progress_repository.dart';
import '../../l10n/l10n.dart';
import '../pro/paywall_screen.dart';
import '../pro/pro_controller.dart';
import '../timer/focus_controller.dart';
import 'farm_board.dart';

/// Kullanıcının çiftliği (alt sekme).
class FarmScreen extends ConsumerWidget {
  const FarmScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final farm = ref.watch(farmProvider).value;
    if (farm == null) return const Scaffold();
    return FarmBoard(
      farm: farm,
      change: ref.read(farmRepositoryProvider).change,
      isPro: ref.watch(isProProvider),
      onPro: () => showPaywall(context),
      seenLevel: ref.watch(settingsProvider.select((s) => s.farmLevelSeen)),
      onLevelSeen: (level) => ref
          .read(settingsProvider.notifier)
          .update(ref.read(settingsProvider).copyWith(farmLevelSeen: level)),
      onFocus: (minutes) {
        ref.read(focusControllerProvider.notifier).start(minutes: minutes);
        context.go(AppRoutes.focus);
      },
      leading: _LevelPill(
        level: LevelProgress.fromXp(ref.watch(progressProvider).value?.xp ?? 0),
      ),
    );
  }
}

/// Seviye ve sıradakine ne kadar kaldığı.
class _LevelPill extends StatelessWidget {
  const _LevelPill({required this.level});
  final LevelProgress level;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.m,
        vertical: AppSpacing.s,
      ),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(AppRadius.chip),
        border: Border.all(color: c.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            context.l10n.farmRegionLevel(level.level),
            style: AppTypography.small.copyWith(
              color: c.text,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(width: AppSpacing.s),
          SizedBox(
            width: 56,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.chip),
              child: LinearProgressIndicator(
                value: level.fraction,
                minHeight: 7,
                color: c.primary,
                backgroundColor: c.line,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
