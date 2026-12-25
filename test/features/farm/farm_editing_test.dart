import 'package:fidan/core/rules/farm_rules.dart';
import 'package:fidan/features/farm/farm_editing.dart';
import 'package:fidan/features/farm/farm_layout.dart';
import 'package:fidan/features/farm/farm_model.dart';
import 'package:fidan/features/farm/farm_samples.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('örnek çiftliklerde her şey uygun yerde, kimlikler tek', () {
    for (final s in FarmSample.values) {
      final farm = sampleFarm(s);
      for (final i in farm.placed) {
        expect(farm.fits(i), isTrue, reason: '$s ${i.id} ${i.cell}');
      }
      expect(farm.items.map((i) => i.id).toSet().length, farm.items.length);
    }
  });

  test('dolu yere, yola, dereye ve satın alınmamış yere konmaz', () {
    final farm = sampleFarm(FarmSample.middle);
    final lamp = farm.newItem(FarmThing.lantern);
    final house = farm.first(FarmThing.house)!;
    expect(farm.fits(lamp.at(house.cells.first)), isFalse);
    FarmItem at(Offset p) => lamp.at(FarmLayout.snap(FarmThing.lantern, p));
    expect(farm.fits(at(const Offset(222, 440))), isFalse, reason: 'yol');
    expect(farm.fits(at(const Offset(100, 850))), isFalse, reason: 'dere');
    expect(farm.fits(at(const Offset(190, 60))), isFalse, reason: 'orman');
    expect(farm.fits(at(const Offset(120, 620))), isTrue);
    // Kendi yerinde her zaman durabilir.
    expect(farm.fits(house), isTrue);
  });

  test('kare hesabı kendi içinde tutarlı', () {
    for (final t in FarmThing.values) {
      for (final c in const [(0, 0), (-7, 4), (9, -3)]) {
        expect(FarmLayout.snap(t, FarmLayout.centerOf(t, c)), c);
      }
    }
  });

  test('ağaç ve süs depoya kalkar, tarla ve bina kalkmaz', () {
    final farm = sampleFarm(FarmSample.middle);
    final tree = farm.first(FarmThing.tree)!;
    final stored = farm.store(tree);
    expect(stored.stored.single.id, tree.id);
    expect(stored.items.length, farm.items.length);
    final field = farm.first(FarmThing.field)!;
    expect(farm.store(field).stored, isEmpty);
  });

  test('süs coin ile alınır', () {
    final farm = sampleFarm(FarmSample.middle);
    final fountain = farm.placeNear(
      farm.newItem(FarmThing.fountain),
      const Offset(120, 620),
    )!;
    final after = farm.buy(fountain);
    expect(after.coins, farm.coins - 200);
    expect(after.newItem(FarmThing.fountain).id, 'fountain_2');
    expect(sampleFarm(FarmSample.start).canAfford(FarmThing.bench), isFalse);
  });

  test('parsel alınınca arazi genişler, coin bir kez düşer', () {
    final farm = sampleFarm(FarmSample.middle);
    final after = farm.buyParcel(FarmParcel.left1);
    expect(after.coins, farm.coins - FarmParcel.left1.price);
    expect(after.items, farm.items);
    // Yeni arazide yer açılır; kilitliyken konmuyordu.
    final lamp = farm.newItem(FarmThing.lantern);
    final cell = FarmLayout.land.entries
        .firstWhere((e) => e.value == FarmParcel.left1)
        .key;
    expect(farm.fits(lamp.at(cell)), isFalse);
    expect(after.fits(lamp.at(cell)), isTrue);
    expect(after.buyParcel(FarmParcel.left1).coins, after.coins);
  });

  test('ilk parsel 5. seviyede, bitişik olanlardan alınır', () {
    final farm = sampleFarm(FarmSample.middle);
    expect(farm.lockOf(FarmParcel.left2), isNull);
    expect(farm.lockOf(FarmParcel.upper1), isNull);
    expect(farm.lockOf(FarmParcel.top5), ParcelLock.neighbor);
    expect(farm.lockOf(FarmParcel.far1), ParcelLock.upper);
    expect(farm.copyWith(coins: 10).lockOf(FarmParcel.left1), ParcelLock.coins);
    // İlk seviyelerde hiçbir parsel alınamaz.
    final start = sampleFarm(FarmSample.start).copyWith(coins: 9999);
    expect(start.lockOf(FarmParcel.left1), ParcelLock.level);
    for (final p in FarmParcel.values.skip(1)) {
      expect(start.lockOf(p), isNotNull, reason: p.name);
      expect(start.buyParcel(p).coins, 9999);
    }
  });

  test('parsel alınınca yanındakiler satışa açılır', () {
    final farm = sampleFarm(FarmSample.middle).copyWith(coins: 9999);
    expect(farm.reaches(FarmParcel.left5), isFalse);
    final one = farm.buyParcel(FarmParcel.left2);
    expect(one.lockOf(FarmParcel.left4), isNull);
    expect(one.lockOf(FarmParcel.left5), isNull);
    expect(one.lockOf(FarmParcel.left6), ParcelLock.neighbor);
    final two = one.buyParcel(FarmParcel.left5);
    expect(two.lockOf(FarmParcel.left6), isNull);
    expect(two.lockOf(FarmParcel.top1), isNull);
    // Haritanın öbür yanı bundan etkilenmez.
    expect(two.lockOf(FarmParcel.right9), ParcelLock.neighbor);
  });

  test('sırayla bütün harita alınabilir', () {
    var farm = sampleFarm(FarmSample.full).copyWith(coins: 99999);
    final left = FarmParcel.values.skip(1).toList();
    while (left.isNotEmpty) {
      final next = left.firstWhere((p) => farm.lockOf(p) == null);
      farm = farm.buyParcel(next);
      left.remove(next);
    }
    expect(farm.parcels, FarmParcel.values.toSet());
  });

  test('karşı kıyı, yukarısı tamamen alınmadan açılmaz', () {
    var farm = sampleFarm(FarmSample.full).copyWith(coins: 99999);
    farm = farm.buyParcel(FarmParcel.right5);
    final upper = FarmParcel.values.where((p) => p.isUpper).toList();
    expect(upper.length, 11);
    while (upper.isNotEmpty) {
      expect(farm.lockOf(FarmParcel.far1), ParcelLock.upper);
      final next = upper.firstWhere((p) => farm.lockOf(p) == null);
      farm = farm.buyParcel(next);
      upper.remove(next);
    }
    expect(farm.lockOf(FarmParcel.far2), ParcelLock.neighbor);
    expect(farm.lockOf(FarmParcel.far1), isNull);
    farm = farm.buyParcel(FarmParcel.far1);
    // Köprünün indiği parselin dört komşusu da açılır.
    for (final p in FarmParcel.values.where((p) => p.name.startsWith('far'))) {
      if (p == FarmParcel.far1) continue;
      expect(farm.lockOf(p), isNull, reason: p.name);
    }
  });

  test('her parselin çevresinde çit var, haritanın kenarına ulaşır', () {
    final lots = {
      for (final (_, _, p, q) in FarmLayout.borders) ...[p, q],
    };
    expect(lots, FarmParcel.values.toSet());
    final xs = [
      for (final (a, b, _, _) in FarmLayout.borders) ...[a.dx, b.dx],
    ];
    expect(xs.any((x) => x <= FarmLayout.world.left), isTrue);
    expect(xs.any((x) => x >= FarmLayout.world.right), isTrue);
    // Çit hep iki farklı parselin arasındadır.
    for (final (_, _, p, q) in FarmLayout.borders) {
      expect(p, isNot(q));
    }
  });

  test('parsellerin boyu ve fiyatı farklı, arada boşluk yok', () {
    final lots = FarmParcel.values.skip(1);
    final sizes = {for (final p in lots) FarmLayout.sizes[p]!};
    expect(sizes.length, lots.length, reason: '${FarmLayout.sizes}');
    expect({for (final p in lots) p.price}.length, lots.length);
    for (final p in lots) {
      expect(FarmLayout.sizes[p], greaterThan(20), reason: p.name);
      expect(FarmLayout.neighbors[p], isNotEmpty, reason: p.name);
      expect(FarmLayout.parcelAt(FarmLayout.signs[p]!), p);
    }
    const w = FarmLayout.world;
    for (var x = w.left + 1; x < w.right; x += 13) {
      for (var y = w.top + 1; y < 690; y += 13) {
        expect(FarmLayout.parcelAt(Offset(x, y)), isNotNull, reason: '$x,$y');
      }
    }
  });
}
