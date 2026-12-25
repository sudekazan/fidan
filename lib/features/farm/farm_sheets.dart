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
