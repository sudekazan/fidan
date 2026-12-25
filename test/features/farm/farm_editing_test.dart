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

  test('dolu yere, yola, dereye ve kilitli bölgeye konmaz', () {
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

  test('bölge açılınca ağaçları kullanıcının olur', () {
    final farm = sampleFarm(FarmSample.middle);
    expect(farm.lockOf(FarmRegion.leftMeadow), isNull);
    expect(farm.lockOf(FarmRegion.deepForest), RegionLock.level);
    final after = farm.open(FarmRegion.leftMeadow);
    expect(after.coins, farm.coins - 150);
    final wild = wildTrees[FarmRegion.leftMeadow]!;
    expect(wild, isNotEmpty);
    expect(after.items.length, farm.items.length + wild.length);
    for (final t in wild) {
      expect(after.fits(t), isTrue);
    }
    // İkinci kez açmak coin götürmez.
    expect(after.open(FarmRegion.leftMeadow).coins, after.coins);
  });

  test('her kilitli bölgede yer ve ağaç var', () {
    for (final r in FarmRegion.values.skip(1)) {
      final cells = FarmLayout.land.values.where((x) => x == r).length;
      expect(cells, greaterThan(60), reason: r.name);
      expect(wildTrees[r]!.length, greaterThan(3), reason: r.name);
    }
  });
}
