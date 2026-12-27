import 'package:fidan/core/rules/farm_rules.dart';
import 'package:fidan/core/rules/game_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  FarmOffer offer(OfferKind kind, int number) =>
      farmOffers.singleWhere((o) => o.kind == kind && o.number == number);

  test('15 dk + 15 dk = 1 süt; ilk 15 dakikada hazır değil', () {
    final half = growSeconds(0, 15 * 60);
    expect(batchesOf(half, cowProduce), 0);
    expect(batchesOf(growSeconds(half, 15 * 60), cowProduce), 1);
  });

  test('artan süre sıradaki ürüne kalır', () {
    final grown = growSeconds(henProduce.seconds, 25 * 60);
    expect(batchesOf(grown, henProduce), 2);
    expect(leftoverOf(grown, henProduce), 10 * 60);
    expect(growSeconds(100, -5), 100);
  });

  test('ürün coinleri plandaki gibi, Pro 2 kat', () {
    expect(harvestCoins(Crop.wheat.produce), 3);
    expect(harvestCoins(Crop.sunflower.produce), 5);
    expect(harvestCoins(Crop.grape.produce), 14);
    expect(harvestCoins(treeProduce), 4);
    // Pahalı ağaç ucuzundan az kazandırmaz; Pro ağaçları çam kadar verir.
    int fruit(String id) => harvestCoins(treeProduceOf(id));
    expect(
      [
        'cam',
        'zeytin',
        'cinar',
        'ihlamur',
        'sedir',
        'mese',
        'kiraz',
        'erguvan',
      ].map(fruit),
      [4, 4, 5, 6, 7, 8, 9, 10],
    );
    for (final s in speciesCatalog.where((s) => s.pro)) {
      expect(fruit(s.id), 4, reason: s.id);
    }
    expect(harvestCoins(cowProduce, isPro: true), 6);
  });

  test('dükkânın toplamı denge hesabıyla aynı', () {
    expect(farmOffers.fold(0, (sum, o) => sum + o.price), 8518);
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

    expect(lock(offer(OfferKind.barn, 1), start, level: 3), OfferLock.level);
    expect(lock(offer(OfferKind.coop, 1), start, coins: 7), OfferLock.coins);
    // İlk seansın coin'i: başlangıç 5, buğday 3, günün ilk seansı 1.
    expect(lock(offer(OfferKind.coop, 1), start, level: 1, coins: 9), isNull);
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
