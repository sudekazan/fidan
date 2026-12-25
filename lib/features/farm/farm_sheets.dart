import 'package:material_ui/material_ui.dart';

import '../../core/rules/farm_rules.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/pills.dart';
import '../../core/widgets/sheet.dart';
import '../../l10n/l10n.dart';
import 'farm_editing.dart';
import 'farm_layout.dart';
import 'farm_model.dart';
import 'farm_names.dart';
import 'farm_thing_view.dart';

/// Süs dükkânı. Seçilen süsü döndürür; coin yeri onaylanınca düşer.
Future<FarmThing?> showDecorSheet(BuildContext context, FarmState farm) =>
    showFidanSheet<FarmThing>(
      context,
      (context) => SheetBody(
        title: context.l10n.farmDecor,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CoinPill(coins: farm.coins),
            const SizedBox(height: AppSpacing.l),
            LayoutBuilder(
              builder: (context, box) {
                const gap = AppSpacing.s;
                final columns = box.maxWidth > 560 ? 5 : 3;
                final width = (box.maxWidth - gap * (columns - 1)) / columns;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    for (final decor in FarmThing.decor)
                      SizedBox(
                        width: width,
                        child: _DecorCard(
                          decor: decor,
                          missing: decor.price! - farm.coins,
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );

class _DecorCard extends StatelessWidget {
  const _DecorCard({required this.decor, required this.missing});
  final FarmThing decor;

  /// Eksik coin; 0 ya da altıysa alınabilir.
  final int missing;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final affordable = missing <= 0;
    return Material(
      color: c.background,
      borderRadius: BorderRadius.circular(AppRadius.card),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: affordable ? () => Navigator.pop(context, decor) : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xs,
            vertical: AppSpacing.m,
          ),
          child: Column(
            children: [
              SizedBox(
                height: 64,
                child: Opacity(
                  opacity: affordable ? 1 : 0.4,
                  child: FarmThingView(thing: decor),
                ),
              ),
              const SizedBox(height: AppSpacing.s),
              Text(
                decorName(l10n, decor),
                textAlign: TextAlign.center,
                style: AppTypography.small.copyWith(
                  color: c.text,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              CoinPill(coins: decor.price!),
              if (!affordable)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  child: Text(
                    l10n.farmNeedsCoins(missing),
                    textAlign: TextAlign.center,
                    style: AppTypography.small.copyWith(color: c.textSecondary),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Parselin fiyatı, boyu ve alma düğmesi. Alınırsa true.
Future<bool> showParcelSheet(
  BuildContext context,
  FarmState farm,
  FarmParcel parcel,
) async {
  final bought = await showFidanSheet<bool>(context, (context) {
    final l10n = context.l10n;
    final lock = farm.lockOf(parcel);
    return SheetBody(
      title: zoneName(l10n, parcel.zone),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.farmRegionInfo(FarmLayout.sizes[parcel]!),
            style: AppTypography.body.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
          // Alınabiliyorsa fiyat zaten düğmede yazar.
          if (lock != null) ...[
            const SizedBox(height: AppSpacing.l),
            Center(child: CoinPill(coins: parcel.price)),
          ],
          const SizedBox(height: AppSpacing.xl),
          FilledButton(
            onPressed: lock == null ? () => Navigator.pop(context, true) : null,
            child: Text(switch (lock) {
              ParcelLock.upper => l10n.farmParcelUpper,
              ParcelLock.neighbor => l10n.farmParcelNeighbor,
              ParcelLock.level => l10n.farmRegionNeedsLevel(parcelLevel),
              ParcelLock.coins => l10n.farmNeedsCoins(
                parcel.price - farm.coins,
              ),
              null => l10n.farmRegionOpen(parcel.price),
            }),
          ),
        ],
      ),
    );
  });
  return bought ?? false;
}
