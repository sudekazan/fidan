import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/rules/game_rules.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sheet.dart';
import '../../data/repositories/progress_repository.dart';
import '../../l10n/l10n.dart';
import '../timer/focus_timer.dart';
import 'species.dart';
import 'tree_view.dart';
import '../pro/paywall_screen.dart';
import '../pro/pro_badge.dart';
import '../pro/pro_controller.dart';
import 'unlock_species.dart';

/// Ağaç koleksiyonu: tüm türler, hikâyeleri, açık olanlar ve coin fiyatları.
Future<void> showCollection(BuildContext context) =>
    showFidanSheet<void>(context, (context) => const _CollectionSheet());

class _CollectionSheet extends ConsumerWidget {
  const _CollectionSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.colors;
    final species = ref.watch(speciesProvider).value ?? const [];
    final isPro = ref.watch(isProProvider);
    final unlocked = {
      for (final s in species)
        if (speciesAvailable(s, isPro)) s.id,
    };
    return SheetBody(
      title: l10n.treeCollection,
      child: Column(
        children: [
          for (final info in speciesCatalog)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.m),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.m),
                decoration: BoxDecoration(
                  color: c.surface,
                  border: Border.all(color: c.line),
                  borderRadius: BorderRadius.circular(AppRadius.card),
                ),
                child: Row(
                  children: [
                    Opacity(
                      opacity: unlocked.contains(info.id) ? 1 : 0.5,
                      child: TreeView(
                        speciesId: info.id,
                        stage: TreeStage.mature,
                        size: 72,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.m),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  speciesName(l10n, info.id),
                                  style: AppTypography.body.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              if (info.pro) ...[
                                const SizedBox(width: AppSpacing.s),
                                const ProBadge(),
                              ],
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            speciesStory(l10n, info.id),
                            style: AppTypography.small.copyWith(
                              color: c.textSecondary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s),
                          if (unlocked.contains(info.id))
                            Row(
                              children: [
                                Icon(
                                  Icons.check_circle_rounded,
                                  size: 16,
                                  color: c.primary,
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Text(
                                  info.pro ? l10n.proIncluded : l10n.unlocked,
                                  style: AppTypography.small.copyWith(
                                    color: c.primary,
                                  ),
                                ),
                              ],
                            )
                          else if (info.pro)
                            OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(48, 44),
                              ),
                              onPressed: () => showPaywall(context),
                              child: Text(l10n.getPro),
                            )
                          else
                            OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(48, 44),
                              ),
                              onPressed: () =>
                                  confirmUnlockSpecies(context, ref, info),
                              icon: const Icon(Icons.lock_rounded, size: 16),
                              label: Text(l10n.unlockFor(info.price)),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
