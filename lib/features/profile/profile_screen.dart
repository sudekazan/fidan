import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/remote_config.dart';
import '../../core/blocking/app_blocking.dart';
import '../../core/api/api.dart';
import '../../core/router.dart';
import '../../core/rules/game_rules.dart';
import '../../core/layout.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/cards.dart';
import '../../core/widgets/pills.dart';
import '../../data/repositories/progress_repository.dart';
import '../../l10n/l10n.dart';
import '../account/account_widgets.dart';
import '../pro/pro_card.dart';
import '../pro/pro_controller.dart';
import '../timer/focus_timer.dart';
import 'badges.dart';
import 'names.dart';

/// Profil (belge 8): seviye, coin ve seri, 14 rozet, Etiketlerim; Ayarlar
/// sağ üstte.
/// Hesap, Pro, Odak koçu, Uygulama engelleme ve bağlantılar kendi
/// aşamalarında eklenir.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.colors;
    final progress = ref.watch(progressProvider).value;
    final badges = ref.watch(badgesProvider).value ?? const [];
    final now = ref.watch(clockProvider)();
    final earned = <BadgeId, DateTime>{};
    for (final b in badges) {
      final id = BadgeId.fromId(b.id);
      if (id != null) earned[id] = b.earnedAt;
    }
    final level = LevelProgress.fromXp(progress?.xp ?? 0);
    final streak = progress == null
        ? 0
        : visibleStreak(
            StreakState(
              current: progress.currentStreak,
              best: progress.bestStreak,
              freezes: progress.streakFreezes,
              lastFocusDate: progress.lastFocusDate,
            ),
            now,
          );

    return SafeArea(
      child: ListView(
        padding: context.pagePadding(top: AppSpacing.l, bottom: AppSpacing.xl),
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(l10n.tabProfile, style: AppTypography.titleLarge),
                ),
              ),
              CoinPill(coins: progress?.coins ?? 0),
              const SizedBox(width: AppSpacing.xs),
              IconButton(
                tooltip: l10n.settings,
                icon: Icon(Icons.settings_outlined, color: c.primary),
                onPressed: () => context.go(AppRoutes.settings),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.l),
          if (ref.watch(accountAvailableProvider)) ...[
            AccountCard(onOpen: () => context.go(AppRoutes.account)),
            const SizedBox(height: AppSpacing.cardGap),
          ],
          if (ref.watch(proVisibleProvider)) ...[
            const ProCard(),
            const SizedBox(height: AppSpacing.cardGap),
          ],
          _LevelCard(level: level),
          const SizedBox(height: AppSpacing.cardGap),
          StatRow(
            children: [
              StatCard(value: '${progress?.coins ?? 0}', label: l10n.statCoins),
              StatCard(
                value: l10n.daysCount(streak),
                label: l10n.statStreak,
                detail: l10n.streakFreezes(
                  progress?.streakFreezes ?? 0,
                  ref.watch(isProProvider)
                      ? FreezeRule.pro.max
                      : FreezeRule.free.max,
                ),
              ),
              StatCard(
                value: l10n.daysCount(progress?.bestStreak ?? 0),
                label: l10n.statBestStreak,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.badgesTitle,
                    style: AppTypography.titleMedium,
                  ),
                ),
              ),
              Text(
                l10n.badgesCount(earned.length, BadgeId.values.length),
                style: AppTypography.small.copyWith(color: c.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.m),
          FidanCard(
            padding: const EdgeInsets.all(AppSpacing.s),
            child: GridView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                // Büyük yazıda iki sütuna iner; adlar kesilmez.
                maxCrossAxisExtent: context.bigText ? 200 : 130,
                // Daire, boşluklar ve iki satır ad.
                mainAxisExtent: 90 + MediaQuery.textScalerOf(context).scale(38),
              ),
              children: [
                for (final id in BadgeId.values)
                  BadgeTile(id: id, earnedAt: earned[id]),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          FidanCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                if (ref.watch(coachAvailableProvider) &&
                    ref.watch(proVisibleProvider)) ...[
                  _NavRow(
                    icon: Icons.psychology_outlined,
                    label: l10n.coachTitle,
                    onTap: () => context.go(AppRoutes.coach),
                  ),
                  Divider(height: 1, color: c.line),
                ],
                if (ref.watch(blockingAvailableProvider)) ...[
                  _NavRow(
                    icon: Icons.block_rounded,
                    label: l10n.blockingTitle,
                    onTap: () => context.go(AppRoutes.blocking),
                  ),
                  Divider(height: 1, color: c.line),
                ],
                _NavRow(
                  icon: Icons.sell_outlined,
                  label: l10n.myTags,
                  onTap: () => context.go(AppRoutes.tags),
                ),
                if (ref.watch(accountAvailableProvider)) ...[
                  Divider(height: 1, color: c.line),
                  _NavRow(
                    icon: Icons.person_outline_rounded,
                    label: l10n.account,
                    onTap: () => context.go(AppRoutes.account),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LevelCard extends StatelessWidget {
  const _LevelCard({required this.level});
  final LevelProgress level;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final title = levelTitleName(l10n, titleForLevel(level.level));
    return FidanCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.levelLabel(level.level, title),
            style: AppTypography.titleMedium,
          ),
          const SizedBox(height: AppSpacing.m),
          Semantics(
            label: l10n.xpProgressA11y(level.xpIntoLevel, level.xpForNext),
            excludeSemantics: true,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: level.fraction,
                minHeight: 8,
                color: c.primary,
                backgroundColor: c.line,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s),
          Text(
            l10n.xpToNext(level.level + 1, level.xpForNext - level.xpIntoLevel),
            style: AppTypography.small.copyWith(color: c.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _NavRow extends StatelessWidget {
  const _NavRow({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ListTile(
      minTileHeight: AppSpacing.minTouch,
      leading: Icon(icon, color: c.primary),
      title: Text(label, style: AppTypography.body.copyWith(color: c.text)),
      trailing: Icon(Icons.chevron_right_rounded, color: c.textSecondary),
      onTap: onTap,
    );
  }
}
