import 'dart:ui' show Offset;

import '../../core/rules/farm_rules.dart';
import 'farm_editing.dart';
import 'farm_layout.dart';
import 'farm_model.dart';

/// Tarla, hayvan, bina ve ağaç satın alma (çiftlik planı 3). Alınamıyorsa
/// aynı durumu döndürür.
extension FarmShop on FarmState {
  FarmOwned get owned => FarmOwned(
    fields: items.where((i) => i.thing == FarmThing.field).length,
    coopTier: coopTier,
    hens: hens.length,
    barnTier: barnTier,
    cows: cows.length,
    trees: {for (final i in items) ?i.species},
  );

  /// Coin'i odak ekranında ödenmiş ağaç yeniden ücret istemez.
  int priceOf(FarmOffer o) => openSpecies.contains(o.species) ? 0 : o.price;

  OfferLock? lockOfOffer(FarmOffer o, {bool isPro = false}) => offerLock(
    o,
    owned,
    level: level,
    coins: coins,
    price: priceOf(o),
    isPro: isPro,
  );

  /// Bu türden sıradaki; hepsi alındıysa null.
  FarmOffer? nextOffer(OfferKind kind) =>
      farmOffers.where((o) => o.kind == kind && !owned.has(o)).firstOrNull;

  /// Haritada yeri seçilecek nesne. Tavuk, inek ve büyütme için null.
  FarmItem? itemOf(FarmOffer o) => switch (o.kind) {
    OfferKind.field => newItem(FarmThing.field),
    OfferKind.coop when o.number == 1 => newItem(FarmThing.henPen),
    OfferKind.barn when o.number == 1 => newItem(FarmThing.barn),
    OfferKind.tree => FarmItem(
      id: 'tree_${o.species}',
      thing: FarmThing.tree,
      species: o.species,
    ),
    _ => null,
  };

  /// İlk ağacı hediye eder: tarlanın yanına dikilir, yer yoksa depoya gider.
  /// Çiftlikte zaten varsa bir şey değişmez.
  FarmState withGift() {
    if (items.any((i) => i.id == 'tree_$giftTree')) return this;
    const tree = FarmItem(
      id: 'tree_$giftTree',
      thing: FarmThing.tree,
      species: giftTree,
    );
    // Tarlanın sağı: evin arkasında kalmasın, çiftlik açılınca görünsün.
    final field = first(FarmThing.field);
    final near = field == null
        ? Offset.zero
        : FarmLayout.center(field) + const Offset(120, 0);
    return put(placeNear(tree, near) ?? tree);
  }

  /// Satın alır. Yeri olan nesne [at] ile, seçilen yerinde gelir. Kümesin ilk
  /// katı bir tavuk, ahırınki bir inek ve ahıra en yakın yerde ağıl getirir.
  FarmState buyOffer(FarmOffer o, {FarmItem? at, bool isPro = false}) {
    if (lockOfOffer(o, isPro: isPro) != null) return this;
    if (itemOf(o) != null && (at == null || !fits(at))) return this;
    final paid = copyWith(coins: coins - priceOf(o));
    final next = at == null ? paid : paid.put(at);
    // Kimlikler sıra numarasından gelir; iki cihazda aynı tavuk bir tanedir.
    List<FarmAnimal> more(List<FarmAnimal> animals, String kind) => [
      ...animals,
      FarmAnimal('${kind}_${animals.length + 1}'),
    ];
    switch (o.kind) {
      case OfferKind.field:
        return next;
      case OfferKind.tree:
        return o.pro
            ? next
            : next.copyWith(openSpecies: {...openSpecies, o.species!});
      case OfferKind.hen:
        return next.copyWith(hens: more(hens, 'hen'));
      case OfferKind.cow:
        return next.copyWith(cows: more(cows, 'cow'));
      case OfferKind.coop:
        return next.copyWith(
          coopTier: o.number,
          hens: o.number == 1 ? more(hens, 'hen') : null,
        );
      case OfferKind.barn:
        if (o.number > 1) return next.copyWith(barnTier: o.number);
        final pen = next.placeNear(
          next.newItem(FarmThing.cowPen),
          FarmLayout.center(at!),
        );
        if (pen == null) return this;
        return next.put(pen).copyWith(barnTier: 1, cows: more(cows, 'cow'));
    }
  }
}
