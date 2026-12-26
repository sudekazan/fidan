import 'package:material_ui/material_ui.dart';

import '../../core/rules/farm_rules.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../l10n/l10n.dart';
import '../forest/leaf_burst.dart';
import 'farm_names.dart';
import 'farm_thing_view.dart';
import 'farm_tool.dart';

/// Seviye atlama kutlaması: [from] seviyesinden sonra açılanları gösterir.
/// Kullanıcı dükkânı açmak isterse true döner.
Future<bool> showLevelDialog(
  BuildContext context, {
  required int from,
  required int to,
  required FarmOwned owned,
  bool isPro = false,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) =>
          _LevelDialog(from: from, to: to, owned: owned, isPro: isPro),
    ) ??
    false;

class _LevelDialog extends StatelessWidget {
  const _LevelDialog({
    required this.from,
    required this.to,
    required this.owned,
    required this.isPro,
  });

  final int from;
  final int to;
  final FarmOwned owned;
  final bool isPro;

  /// Açılanların adı ve resmi; aynı ad bir kez. Hediye gelen ağaç zaten var.
  Map<String, Widget> _news(AppLocalizations l10n) => {
    for (final crop in Crop.values)
      if (crop.level > from && crop.level <= to)
        cropName(l10n, crop): FarmIcon(iconOfCrop(crop)),
    for (final o in offersUnlocked(from, to))
      if ((!o.pro || isPro) && !owned.has(o))
        offerName(l10n, o): FarmOfferView(kind: o.kind, species: o.species),
    if (parcelLevel > from && parcelLevel <= to)
      l10n.farmNewLand: const FarmLandView(),
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final news = _news(l10n);
    return Dialog(
      backgroundColor: c.surface,
      insetPadding: const EdgeInsets.all(AppSpacing.xl),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: LeafBurst(
                  leafColor: c.primary,
                  coinColor: c.coin,
                  origin: Alignment.center,
                  child: Pop(
                    child: Container(
                      width: 84,
                      height: 84,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: c.primary,
                        shape: BoxShape.circle,
                        border: Border.all(color: c.coin, width: 4),
                      ),
                      child: ExcludeSemantics(
                        child: Text(
                          '$to',
                          style: AppTypography.titleLarge.copyWith(
                            color: c.onPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.l),
              Text(
                l10n.farmLevelTitle(to),
                textAlign: TextAlign.center,
                style: AppTypography.titleLarge,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                news.isEmpty ? l10n.farmLevelNothing : l10n.farmLevelNew,
                textAlign: TextAlign.center,
                style: AppTypography.body.copyWith(color: c.textSecondary),
              ),
              if (news.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.l),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: AppSpacing.s,
                  runSpacing: AppSpacing.m,
                  children: [
                    for (final MapEntry(key: name, value: art) in news.entries)
                      SizedBox(
                        width: MediaQuery.textScalerOf(context)
                            .scale(84)
                            .clamp(84, 132),
                        child: Column(
                          children: [
                            SizedBox(height: 56, child: art),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              name,
                              textAlign: TextAlign.center,
                              style: AppTypography.small.copyWith(
                                color: c.text,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: AppSpacing.xl),
              if (news.isNotEmpty) ...[
                FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: Text(l10n.farmOpenShop),
                ),
                const SizedBox(height: AppSpacing.s),
              ],
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(l10n.farmClose),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
