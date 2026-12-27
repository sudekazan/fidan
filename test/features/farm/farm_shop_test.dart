import 'package:fidan/core/rules/farm_rules.dart';
import 'package:fidan/features/farm/farm_editing.dart';
import 'package:fidan/features/farm/farm_layout.dart';
import 'package:fidan/features/farm/farm_model.dart';
import 'package:fidan/features/farm/farm_samples.dart';
import 'package:fidan/features/farm/farm_shop.dart';
import 'package:fidan/features/farm/farm_shop_sheet.dart';
import 'package:flutter_test/flutter_test.dart';

FarmState farmAt({required int level, required int coins}) {
  final f = sampleFarm(FarmSample.start);
  return FarmState(
    items: f.items,
    level: level,
    coins: coins,
    openSpecies: const {'cam'},
  );
}

FarmOffer offer(OfferKind kind, [int number = 1]) =>
    farmOffers.firstWhere((o) => o.kind == kind && o.number == number);

FarmOffer tree(String id) => farmOffers.firstWhere((o) => o.species == id);

/// Dükkândan alır; yeri gerekiyorsa haritanın ortasına en yakın yere koyar.
FarmState buy(FarmState f, FarmOffer o, {bool isPro = false}) {
  final item = f.itemOf(o);
  return f.buyOffer(
    o,
    at: item == null ? null : f.placeNear(item, FarmLayout.home),
    isPro: isPro,
  );
}

void main() {
  test('kümes: coin düşer, bir tavukla gelir', () {
    final f = buy(farmAt(level: 1, coins: 9), offer(OfferKind.coop));
    expect((f.coins, f.coopTier, f.hens.length), (1, 1, 1));
    expect(f.first(FarmThing.henPen), isNotNull);
  });

  test('ahır: bir inek ve ağılla gelir, ikisi de uygun yerde', () {
    final f = buy(farmAt(level: 4, coins: 80), offer(OfferKind.barn));
    expect((f.coins, f.barnTier, f.cows.single.id), (0, 1, 'cow_1'));
    for (final t in [FarmThing.barn, FarmThing.cowPen]) {
      expect(f.fits(f.first(t)!), isTrue, reason: t.name);
    }
  });

  test('seviye, coin, sıra ya da yer uygun değilse hiçbir şey değişmez', () {
    final low = farmAt(level: 1, coins: 999);
    expect(buy(low, offer(OfferKind.barn)), same(low));
    final poor = farmAt(level: 2, coins: 7);
    expect(buy(poor, offer(OfferKind.coop)), same(poor));
    final noCoop = farmAt(level: 2, coins: 999);
    expect(buy(noCoop, offer(OfferKind.hen, 2)), same(noCoop));
    final field = noCoop.itemOf(offer(OfferKind.coop))!;
    final onHouse = field.at(noCoop.first(FarmThing.house)!.cell);
    expect(noCoop.buyOffer(offer(OfferKind.coop), at: onHouse), same(noCoop));
  });

  test('ağaç: açık tür ücretsiz, alınan tür açılır, ikinci kez alınmaz', () {
    var f = buy(farmAt(level: 2, coins: 30), tree('cam'));
    expect(f.coins, 30);
    f = buy(f, tree('zeytin'));
    expect(f.coins, 0);
    expect(f.openSpecies, {'cam', 'zeytin'});
    expect(f.lockOfOffer(tree('zeytin')), OfferLock.owned);
    expect(buy(f, tree('cam')), same(f));
  });

  test('Pro ağacı yalnızca Pro kullanıcıya, coin almadan', () {
    final f = farmAt(level: 2, coins: 10);
    final pro = farmOffers.firstWhere((o) => o.pro);
    expect(buy(f, pro), same(f));
    final got = buy(f, pro, isPro: true);
    expect(got.coins, 10);
    expect(got.owned.trees, {pro.species});
    expect(got.openSpecies, f.openSpecies);
  });

  test('dükkân alınabilecek bir şey olan sekmede açılır', () {
    const first = ShopTab.animals;
    // İlk seanstan sonra yalnızca kümes alınabilir.
    var f = farmAt(level: 1, coins: 9);
    expect(openingTab(f, first), ShopTab.buildings);
    // Kümes alınınca tavuk açılana kadar sekme değişmez; süse atlanmaz.
    f = buy(f, offer(OfferKind.coop)).copyWith(coins: 10);
    expect(openingTab(f, first), first);
    expect(openingTab(f, ShopTab.decor), ShopTab.decor);
    // Son sekmede alınabilecek bir şey varsa orada kalınır.
    final rich = farmAt(level: 2, coins: 99);
    expect(openingTab(rich, ShopTab.trees), ShopTab.trees);
    expect(openingTab(rich, first), ShopTab.buildings);
  });

  test('parsel almadan da dükkândaki her şey sığar', () {
    var f = farmAt(level: 13, coins: 99999);
    final left = [...farmOffers];
    while (left.isNotEmpty) {
      final o = left.firstWhere((o) => f.lockOfOffer(o, isPro: true) == null);
      final next = buy(f, o, isPro: true);
      expect(next, isNot(same(f)), reason: '${o.kind.name} ${o.number}');
      f = next;
      left.remove(o);
    }
    expect((f.owned.fields, f.hens.length, f.cows.length), (6, 8, 8));
    expect((f.barnTier, f.coopTier, f.owned.trees.length), (3, 3, 12));
    expect(f.items.map((i) => i.id).toSet().length, f.items.length);
    for (final i in f.placed) {
      expect(f.fits(i), isTrue, reason: i.id);
    }
  });
}
