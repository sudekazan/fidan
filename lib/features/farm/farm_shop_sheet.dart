import 'package:material_ui/material_ui.dart';

import '../../core/layout.dart';
import '../../core/rules/farm_rules.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/pills.dart';
import '../../core/widgets/sheet.dart';
import '../../l10n/l10n.dart';
import '../pro/pro_badge.dart';
import 'farm_editing.dart';
import 'farm_model.dart';
import 'farm_names.dart';
import 'farm_shop.dart';
import 'farm_thing_view.dart';

enum ShopTab { animals, buildings, trees, decor }

/// Dükkânın açılacağı sekme: [last] sekmesinde alınabilecek bir şey varsa
/// orası, yoksa alınabileni olan ilk sekme. Süsler kendiliğinden açılmaz:
/// neredeyse hep alınabilir ama coin kazandırmaz.
ShopTab openingTab(FarmState farm, ShopTab last, {bool isPro = false}) {
  bool offers(List<OfferKind> kinds) => farmOffers.any(
    (o) => kinds.contains(o.kind) && farm.lockOfOffer(o, isPro: isPro) == null,
  );
  bool canBuy(ShopTab tab) => switch (tab) {
    ShopTab.animals => offers([OfferKind.hen, OfferKind.cow]),
    ShopTab.buildings => offers([
      OfferKind.field,
      OfferKind.coop,
      OfferKind.barn,
    ]),
    ShopTab.trees => offers([OfferKind.tree]),
    ShopTab.decor => FarmThing.decor.any(farm.canAfford),
  };
  if (canBuy(last)) return last;
  return ShopTab.values
          .where((t) => t != ShopTab.decor && canBuy(t))
          .firstOrNull ??
      last;
}

/// Dükkânda dokunulan: çiftliğin bir parçası, bir süs ya da Pro ağacı.
sealed class ShopChoice {
  const ShopChoice();
}

class OfferChoice extends ShopChoice {
  const OfferChoice(this.offer);
  final FarmOffer offer;
}

class DecorChoice extends ShopChoice {
  const DecorChoice(this.decor);
  final FarmThing decor;
}

/// Pro'ya özel ağaca dokunuldu, kullanıcı Pro değil.
class ProChoice extends ShopChoice {
  const ProChoice();
}

/// Dükkân. Yalnızca seçileni döndürür; coin'i çağıran düşer.
Future<ShopChoice?> showShopSheet(
  BuildContext context,
  FarmState farm, {
  required ShopTab tab,
  required ValueChanged<ShopTab> onTab,
  bool isPro = false,
  bool showPro = true,
}) => showFidanSheet<ShopChoice>(
  context,
  (context) => _ShopSheet(
    farm: farm,
    tab: tab,
    onTab: onTab,
    isPro: isPro,
    showPro: isPro || showPro,
  ),
);

class _ShopSheet extends StatefulWidget {
  const _ShopSheet({
    required this.farm,
    required this.tab,
    required this.onTab,
    required this.isPro,
    required this.showPro,
  });

  final FarmState farm;
  final ShopTab tab;

  /// Dükkân yeniden açılınca son sekmede kalsın diye.
  final ValueChanged<ShopTab> onTab;
  final bool isPro;

  /// Pro ağaçları listelensin mi?
  final bool showPro;

  @override
  State<_ShopSheet> createState() => _ShopSheetState();
}

class _ShopSheetState extends State<_ShopSheet> {
  late var _tab = widget.tab;

  FarmState get _farm => widget.farm;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SheetBody(
      title: l10n.farmShop,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CoinPill(coins: _farm.coins),
          const SizedBox(height: AppSpacing.l),
          Wrap(
            spacing: AppSpacing.s,
            runSpacing: AppSpacing.s,
            children: [
              for (final t in ShopTab.values)
                _TabPill(
                  label: switch (t) {
                    ShopTab.animals => l10n.farmShopAnimals,
                    ShopTab.buildings => l10n.farmShopBuildings,
                    ShopTab.trees => l10n.farmShopTrees,
                    ShopTab.decor => l10n.farmDecor,
                  },
                  selected: t == _tab,
                  onTap: () {
                    setState(() => _tab = t);
                    widget.onTab(t);
                  },
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.l),
          LayoutBuilder(
            builder: (context, box) {
              const gap = AppSpacing.s;
              final cards = _cards(context);
              // Az kart varsa geniş durur.
              final columns = cards.length.clamp(
                2,
                box.maxWidth > 560
                    ? 5
                    : context.bigText
                    ? 2
                    : 3,
              );
              // Aynı satırdaki kartlar eşit boyda durur.
              return Column(
                spacing: gap,
                children: [
                  for (var r = 0; r < cards.length; r += columns)
                    IntrinsicHeight(
                      child: Row(
                        spacing: gap,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var k = r; k < r + columns; k++)
                            Expanded(
                              child: k < cards.length
                                  ? cards[k]
                                  : const SizedBox(),
                            ),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  List<Widget> _cards(BuildContext context) => switch (_tab) {
    ShopTab.animals => [
      _next(context, OfferKind.hen),
      _next(context, OfferKind.cow),
    ],
    ShopTab.buildings => [
      _next(context, OfferKind.field),
      _next(context, OfferKind.coop),
      _next(context, OfferKind.barn),
    ],
    ShopTab.trees => [
      // Coin'le alınanlar önce, Pro ağaçları sonda.
      for (final pro in [false, if (widget.showPro) true])
        for (final o in farmOffers)
          if (o.kind == OfferKind.tree && o.pro == pro) _offer(context, o),
    ],
    ShopTab.decor => [
      for (final decor in FarmThing.decor) _decor(context, decor),
    ],
  };

  /// Sırayla alınanlarda yalnızca sıradaki görünür.
  Widget _next(BuildContext context, OfferKind kind) {
    final l10n = context.l10n;
    final last = farmOffers.lastWhere((o) => o.kind == kind);
    final next = _farm.nextOffer(kind);
    return next == null
        ? _ShopCard(
            art: FarmOfferView(kind: kind),
            name: offerName(l10n, last),
            details: _details(l10n, last),
            note: l10n.farmAllBought,
            done: true,
          )
        : _offer(context, next);
  }

  Widget _offer(BuildContext context, FarmOffer o) {
    final l10n = context.l10n;
    final lock = _farm.lockOfOffer(o, isPro: widget.isPro);
    final price = _farm.priceOf(o);
    return _ShopCard(
      art: FarmOfferView(kind: o.kind, species: o.species),
      name: offerName(l10n, o),
      details: _details(l10n, o),
      price: lock == OfferLock.owned || o.pro ? null : price,
      pro: o.pro,
      note: switch (lock) {
        OfferLock.owned => l10n.farmOnFarm,
        OfferLock.level => l10n.farmRegionNeedsLevel(o.level),
        OfferLock.previous => switch (o.kind) {
          OfferKind.hen =>
            _farm.coopTier == 0 ? l10n.farmNeedsCoop : l10n.farmNeedsBiggerCoop,
          _ =>
            _farm.barnTier == 0 ? l10n.farmNeedsBarn : l10n.farmNeedsBiggerBarn,
        },
        OfferLock.coins => l10n.farmNeedsCoins(price - _farm.coins),
        OfferLock.pro || null => null,
      },
      done: lock == OfferLock.owned,
      onTap: switch (lock) {
        null => () => Navigator.pop(context, OfferChoice(o)),
        OfferLock.pro => () => Navigator.pop(context, const ProChoice()),
        _ => null,
      },
    );
  }

  List<String> _details(AppLocalizations l10n, FarmOffer o) {
    String yield(Produce p) =>
        l10n.farmYield(harvestCoins(p, isPro: widget.isPro), p.minutes);
    final owned = _farm.owned;
    return switch (o.kind) {
      OfferKind.hen => [
        if (_farm.coopTier > 0)
          l10n.farmOwnedCount(owned.hens, animalCapacity(_farm.coopTier)),
        yield(henProduce),
      ],
      OfferKind.cow => [
        if (_farm.barnTier > 0)
          l10n.farmOwnedCount(owned.cows, animalCapacity(_farm.barnTier)),
        yield(cowProduce),
      ],
      OfferKind.field => [
        l10n.farmOwnedCount(
          owned.fields,
          farmOffers.lastWhere((f) => f.kind == OfferKind.field).number,
        ),
      ],
      OfferKind.coop => [
        l10n.farmHoldsHens(animalCapacity(o.number)),
        if (o.number == 1) l10n.farmComesWithHen,
      ],
      OfferKind.barn => [
        l10n.farmHoldsCows(animalCapacity(o.number)),
        if (o.number == 1) l10n.farmComesWithCow,
      ],
      OfferKind.tree => [yield(treeProduceOf(o.species))],
    };
  }

  Widget _decor(BuildContext context, FarmThing decor) {
    final l10n = context.l10n;
    final affordable = _farm.canAfford(decor);
    return _ShopCard(
      art: FarmThingView(thing: decor),
      name: decorName(l10n, decor),
      price: decor.price,
      note: affordable ? null : l10n.farmNeedsCoins(decor.price! - _farm.coins),
      onTap: affordable
          ? () => Navigator.pop(context, DecorChoice(decor))
          : null,
    );
  }
}

class _TabPill extends StatelessWidget {
  const _TabPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? c.primary : c.background,
        borderRadius: BorderRadius.circular(AppRadius.chip),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSpacing.minTouch),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
              child: Center(
                widthFactor: 1,
                child: Text(
                  label,
                  style: AppTypography.small.copyWith(
                    color: selected ? c.onPrimary : c.text,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Resim, ad, kısa bilgi ve fiyat. Alınamıyorsa nedeni [note]'ta yazar.
class _ShopCard extends StatelessWidget {
  const _ShopCard({
    required this.art,
    required this.name,
    this.details = const [],
    this.price,
    this.pro = false,
    this.note,
    this.done = false,
    this.onTap,
  });

  final Widget art;
  final String name;
  final List<String> details;
  final int? price;
  final bool pro;
  final String? note;

  /// Zaten alındı: resim soluk değil, işaretli durur.
  final bool done;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final small = AppTypography.small.copyWith(color: c.textSecondary);
    return Semantics(
      button: onTap != null,
      child: Material(
        color: c.background,
        borderRadius: BorderRadius.circular(AppRadius.card),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xs,
              vertical: AppSpacing.m,
            ),
            child: Column(
              spacing: AppSpacing.xs,
              children: [
                SizedBox(
                  height: 64,
                  child: Opacity(
                    opacity: onTap != null || done ? 1 : 0.4,
                    child: art,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  name,
                  textAlign: TextAlign.center,
                  style: AppTypography.small.copyWith(
                    color: c.text,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                for (final line in details)
                  Text(line, textAlign: TextAlign.center, style: small),
                if (pro) const ProBadge(),
                if (price case final price?)
                  price == 0
                      ? Text(
                          context.l10n.farmFree,
                          style: small.copyWith(
                            color: c.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        )
                      : CoinPill(coins: price),
                if (done)
                  Icon(Icons.check_circle_rounded, size: 20, color: c.primary),
                if (note case final note?)
                  Text(note, textAlign: TextAlign.center, style: small),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
