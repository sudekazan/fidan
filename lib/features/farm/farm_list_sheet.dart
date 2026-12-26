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
import 'farm_outlook.dart';
import 'farm_work.dart';

/// Çiftliğin liste hâli: ekran okuyucu kullananlar haritayı görmeden toplar,
/// eker ve arazi alır. Bir parsele dokunulursa onu döndürür.
Future<FarmParcel?> showFarmList(
  BuildContext context,
  FarmState farm, {
  required FarmState Function(FarmState Function(FarmState farm) change) change,
  bool isPro = false,
}) => showFidanSheet<FarmParcel>(
  context,
  (context) => _FarmList(farm: farm, change: change, isPro: isPro),
);

class _FarmList extends StatefulWidget {
  const _FarmList({
    required this.farm,
    required this.change,
    required this.isPro,
  });

  final FarmState farm;

  /// Kuralı çiftliğe uygular, yeni durumu döndürür.
  final FarmState Function(FarmState Function(FarmState farm) change) change;
  final bool isPro;

  @override
  State<_FarmList> createState() => _FarmListState();
}

class _FarmListState extends State<_FarmList> {
  late var _farm = widget.farm;

  void _do(FarmState Function(FarmState farm) change) =>
      setState(() => _farm = widget.change(change));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isPro = widget.isPro;
    final land = [
      for (final p in FarmParcel.values)
        if (_farm.reaches(p)) p,
    ];
    return SheetBody(
      title: l10n.farmList,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.m,
        children: [
          // Toplayınca yeni bakiye okunur.
          Align(
            alignment: Alignment.centerLeft,
            child: Semantics(
              liveRegion: true,
              child: CoinPill(coins: _farm.coins),
            ),
          ),
          if (_farm.hasReady)
            FilledButton(
              onPressed: () => _do((f) => f.gatherAll(isPro: isPro)),
              child: Text(l10n.farmCollectAll),
            ),
          for (final (k, field) in _farm.fields.indexed)
            _Row(
              name: field.crop == null
                  ? l10n.farmFieldNumber(k + 1)
                  : '${l10n.farmFieldNumber(k + 1)}, '
                        '${cropName(l10n, field.crop!)}',
              state: field.crop == null
                  ? l10n.farmFieldEmpty
                  : _state(l10n, field.produce!, field.seconds),
              actions: {
                if (field.ready)
                  l10n.farmCollectOne(cropName(l10n, field.crop!)): () =>
                      _do((f) => f.reap(field.id, isPro: isPro)),
                for (final crop in Crop.values)
                  if (_farm.canSow(field, crop))
                    l10n.farmSow(cropName(l10n, crop)): () =>
                        _do((f) => f.sow(field.id, crop)),
              },
            ),
          for (final o in _farm.outlook)
            if (_gathering(o.product) case final what?)
              _Row(
                name: productName(l10n, o.product),
                state: o.ready > 0
                    ? '${l10n.focusReadyNow} ×${o.ready}'
                    : l10n.focusWillNeed(o.minutesLeft),
                actions: {
                  if (o.ready > 0)
                    l10n.farmCollectOne(productName(l10n, o.product)): () =>
                        _do((f) => f.gather(what, isPro: isPro)),
                },
              ),
          if (land.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.s),
            Semantics(
              header: true,
              child: Text(
                l10n.farmLandForSale,
                style: AppTypography.titleMedium,
              ),
            ),
            for (final p in land)
              _Row(
                name: zoneName(l10n, p.zone),
                state: l10n.farmRegionInfo(FarmLayout.sizes[p]!),
                actions: {
                  l10n.farmRegionOpen(p.price): () => Navigator.pop(context, p),
                },
              ),
          ],
        ],
      ),
    );
  }

  String _state(AppLocalizations l10n, Produce p, int seconds) =>
      seconds >= p.seconds
      ? l10n.focusReadyNow
      : l10n.focusWillNeed(((p.seconds - seconds) / 60).ceil());

  static Gathering? _gathering(FarmProduct p) => switch (p) {
    FarmProduct.eggs => Gathering.eggs,
    FarmProduct.milk => Gathering.milk,
    FarmProduct.fruit => Gathering.fruit,
    _ => null,
  };
}

/// Adı, durumu ve yapılabilecekler. Ad ve durum birlikte okunur.
class _Row extends StatelessWidget {
  const _Row({required this.name, required this.state, required this.actions});
  final String name;
  final String state;
  final Map<String, VoidCallback> actions;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.m),
      decoration: BoxDecoration(
        color: c.background,
        borderRadius: BorderRadius.circular(AppRadius.button),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: AppTypography.body.copyWith(
                    color: c.text,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  state,
                  style: AppTypography.small.copyWith(color: c.textSecondary),
                ),
              ],
            ),
          ),
          if (actions.isNotEmpty)
            Wrap(
              spacing: AppSpacing.s,
              children: [
                for (final MapEntry(key: label, value: act) in actions.entries)
                  TextButton(onPressed: act, child: Text(label)),
              ],
            ),
        ],
      ),
    );
  }
}
