import 'package:fidan/core/rules/farm_rules.dart';
import 'package:fidan/core/rules/game_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  FarmOffer offer(OfferKind kind, int number) =>
      farmOffers.singleWhere((o) => o.kind == kind && o.number == number);

  test('15 dk + 15 dk = 1 süt; ilk 15 dakikada hazır değil', () {
    final half = growSeconds(0, 15 * 60, cowProduce);
    expect(half, lessThan(cowProduce.seconds));
    expect(growSeconds(half, 15 * 60, cowProduce), cowProduce.seconds);
  });

  test('hazır ürün bekler, artan süre yazılmaz', () {
    expect(growSeconds(0, 25 * 60, henProduce), henProduce.seconds);
    expect(
      growSeconds(henProduce.seconds, 25 * 60, henProduce),
      henProduce.seconds,
    );
    expect(growSeconds(100, -5, henProduce), 100);
  });

  test('ürün coinleri plandaki gibi, Pro 2 kat', () {
    expect(harvestCoins(Crop.wheat.produce), 3);
    expect(harvestCoins(Crop.sunflower.produce), 5);
    expect(harvestCoins(Crop.grape.produce), 14);
    expect(harvestCoins(treeProduce), 4);
    expect(harvestCoins(cowProduce, isPro: true), 6);
  });

  test('dükkânın toplamı denge hesabıyla aynı', () {
    expect(farmOffers.fold(0, (sum, o) => sum + o.price), 8525);
    // Ağaç fiyatları ormandakiyle aynı kaynaktan sapmasın.
    for (final s in speciesCatalog) {
      final o = farmOffers.singleWhere((o) => o.species == s.id);
      expect(o.price, s.price, reason: s.id);
      expect(o.pro, s.pro, reason: s.id);
    }
  });

  test('sırayla, seviyeyle ve coinle alınır', () {
    const start = FarmOwned();
    OfferLock? lock(
      FarmOffer o,
      FarmOwned owned, {
      int level = 13,
      int coins = 9999,
      bool isPro = false,
    }) => offerLock(o, owned, level: level, coins: coins, isPro: isPro);

    expect(lock(offer(OfferKind.coop, 1), start, level: 1), OfferLock.level);
    expect(lock(offer(OfferKind.coop, 1), start, coins: 14), OfferLock.coins);
    expect(lock(offer(OfferKind.coop, 1), start, level: 2, coins: 15), isNull);
    expect(lock(offer(OfferKind.hen, 2), start), OfferLock.previous);
    expect(lock(offer(OfferKind.field, 3), start), OfferLock.previous);
    expect(lock(offer(OfferKind.field, 2), start), isNull);

    const threeHens = FarmOwned(coopTier: 1, hens: 3);
    // Kümes dolu: önce 2. kat.
    expect(lock(offer(OfferKind.hen, 4), threeHens), OfferLock.previous);
    expect(lock(offer(OfferKind.coop, 2), threeHens), isNull);
    expect(lock(offer(OfferKind.hen, 3), threeHens), OfferLock.owned);

    final pro = farmOffers.firstWhere((o) => o.pro);
    expect(lock(pro, start), OfferLock.pro);
    expect(lock(pro, start, isPro: true), isNull);
  });

  test('sırayla alınınca dükkândaki her şey alınabilir', () {
    var owned = const FarmOwned();
    final left = [...farmOffers];
    while (left.isNotEmpty) {
      final o = left.firstWhere(
        (o) => offerLock(o, owned, level: 13, coins: 9999, isPro: true) == null,
      );
      left.remove(o);
      int next(OfferKind k, int now) => o.kind == k ? now + 1 : now;
      owned = FarmOwned(
        fields: next(OfferKind.field, owned.fields),
        coopTier: next(OfferKind.coop, owned.coopTier),
        // Binanın 1. katı bir hayvanla gelir.
        hens: o.kind == OfferKind.coop && o.number == 1
            ? 1
            : next(OfferKind.hen, owned.hens),
        barnTier: next(OfferKind.barn, owned.barnTier),
        cows: o.kind == OfferKind.barn && o.number == 1
            ? 1
            : next(OfferKind.cow, owned.cows),
        trees: {...owned.trees, ?o.species},
      );
    }
    expect((owned.fields, owned.hens, owned.cows), (6, 8, 8));
    expect(owned.trees.length, 12);
  });
}
