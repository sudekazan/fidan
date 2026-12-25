import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../data/repositories/farm_repository.dart';
import '../../../l10n/l10n.dart';
import '../../farm/art/farm_art.dart';
import '../../farm/farm_outlook.dart';
import '../../farm/farm_thing_view.dart';
import '../../farm/product_row.dart';

/// Seanstan önce: bu süre sonunda çiftlikte neler hazır olacak?
/// [minutes] boşsa kronometre; o zaman kalan süreler yazar.
class SessionPlan extends ConsumerWidget {
  const SessionPlan({super.key, required this.minutes});
  final int? minutes;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final farm = ref.watch(farmProvider).value;
    if (farm == null) return const SizedBox();
    final rows = farm.outlookAfter(Duration(minutes: minutes ?? 0));
    void openFarm() => context.go(AppRoutes.farm);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.m,
      children: [
        // Hazır ürün toplanmadan yenisi büyümez; boşa odaklanılmasın.
        if (farm.hasReady)
          FarmNudge(
            text: l10n.focusWaiting,
            icon: const FarmIcon(FarmArt.sickle),
            onTap: openFarm,
          )
        else if (farm.hasEmptyField)
          FarmNudge(
            text: l10n.focusEmptyField,
            icon: const FarmIcon(FarmArt.wheatSprout),
            onTap: openFarm,
          ),
        if (rows.isNotEmpty)
          ProductCard(
            title: switch (minutes) {
              final n? => l10n.focusPlanTitle(n),
              null => l10n.focusPlanStopwatch,
            },
            rows: [
              for (final r in rows)
                ProductRow(
                  r,
                  key: ValueKey(r.product),
                  ready: l10n.focusWillBeReady,
                ),
            ],
          ),
      ],
    );
  }
}
