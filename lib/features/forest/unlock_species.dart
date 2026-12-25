import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/rules/game_rules.dart';
import '../../data/repositories/progress_repository.dart';
import '../../l10n/l10n.dart';
import 'species.dart';

/// Kilitli türü açma onayı; coin yetmezse kaç coin eksik olduğunu söyler.
/// Açıldıysa true döner.
Future<bool> confirmUnlockSpecies(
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
      content: missing > 0 ? Text(l10n.farmNeedsCoins(missing)) : null,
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
  if (unlock != true) return false;
  final result = await ref
      .read(progressRepositoryProvider)
      .unlockSpecies(info.id);
  return result == UnlockResult.unlocked;
}
