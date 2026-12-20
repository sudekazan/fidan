import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format.dart';
import '../../../core/rules/game_rules.dart';
import '../../../core/settings/settings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/sheet.dart';
import '../../../data/repositories/progress_repository.dart';
import '../../../l10n/l10n.dart';
import '../../forest/species.dart';
import '../../forest/tree_view.dart';
import '../focus_timer.dart';

/// Ağaç seç: açık türler seçilir, kilitliler coin ile açılır.
Future<void> showTreePicker(BuildContext context) =>
    showFidanSheet<void>(context, (context) => const _TreePickerSheet());

class _TreePickerSheet extends ConsumerWidget {
  const _TreePickerSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final species = ref.watch(speciesProvider).value ?? const [];
    final unlocked = {
      for (final s in species)
        if (s.isUnlocked) s.id,
    };
    final selected = ref.watch(settingsProvider).speciesId;

    void select(String id) {
      final ctrl = ref.read(settingsProvider.notifier);
      ctrl.update(ref.read(settingsProvider).copyWith(speciesId: id));
      Navigator.pop(context);
    }

    return SheetBody(
      title: l10n.chooseTree,
      child: GridView.count(
        crossAxisCount: 4,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: AppSpacing.s,
        crossAxisSpacing: AppSpacing.s,
        childAspectRatio: 0.72,
        children: [
          for (final info in speciesCatalog)
            _TreeCell(
              label: speciesName(l10n, info.id),
              selected: selected == info.id,
              locked: !unlocked.contains(info.id),
              price: info.price,
              tree: TreeView(
                speciesId: info.id,
                stage: TreeStage.mature,
                size: 56,
              ),
              onTap: unlocked.contains(info.id)
                  ? () => select(info.id)
                  : () => _confirmUnlock(context, ref, info),
            ),
          _TreeCell(
            label: l10n.randomTree,
            selected: selected == randomSpecies,
            tree: Icon(
              Icons.shuffle_rounded,
              size: 32,
              color: context.colors.primary,
            ),
            onTap: () => select(randomSpecies),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmUnlock(
    BuildContext context,
    WidgetRef ref,
    SpeciesInfo info,
  ) async {
    final l10n = context.l10n;
    final coins = ref.read(progressProvider).value?.coins ?? 0;
    final missing = info.price - coins;
    final unlock = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(speciesName(l10n, info.id)),
        content: missing > 0
            ? Text(
                l10n.notEnoughCoins(missing, formatMinutes(l10n, missing * 5)),
              )
            : null,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.notNow),
          ),
          if (missing <= 0)
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.unlockFor(info.price)),
            ),
        ],
      ),
    );
    if (unlock != true) return;
    final result = await ref
        .read(progressRepositoryProvider)
        .unlockSpecies(info.id);
    if (result == UnlockResult.unlocked) {
      await ref
          .read(settingsProvider.notifier)
          .update(ref.read(settingsProvider).copyWith(speciesId: info.id));
      if (context.mounted) Navigator.pop(context);
    }
  }
}

class _TreeCell extends StatelessWidget {
  const _TreeCell({
    required this.label,
    required this.tree,
    required this.onTap,
    this.selected = false,
    this.locked = false,
    this.price = 0,
  });

  final String label;
  final Widget tree;
  final VoidCallback onTap;
  final bool selected;
  final bool locked;
  final int price;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      label: locked ? '$label, ${context.l10n.coinsA11y(price)}' : label,
      excludeSemantics: true,
      child: Material(
        color: selected ? c.primaryContainer : c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.button),
          side: BorderSide(color: selected ? c.primary : c.line),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.button),
          onTap: onTap,
          child: Opacity(
            opacity: locked ? 0.45 : 1,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xs),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(height: 56, child: Center(child: tree)),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    style: AppTypography.small.copyWith(
                      color: c.text,
                      fontSize: 12,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (locked)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.lock_rounded,
                          size: 11,
                          color: c.textSecondary,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          '$price',
                          style: AppTypography.small.copyWith(
                            color: c.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
