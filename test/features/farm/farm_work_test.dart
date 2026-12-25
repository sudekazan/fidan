import 'package:fidan/core/rules/farm_rules.dart';
import 'package:fidan/features/farm/farm_model.dart';
import 'package:fidan/features/farm/farm_scene.dart';
import 'package:fidan/features/farm/farm_work.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  FarmItem field(String id, Crop? crop, int minutes) => FarmItem(
    id: id,
    thing: FarmThing.field,
    cell: const (0, 0),
    crop: crop,
    seconds: minutes * 60,
  );

  test('hazır olmayan tarla biçilmez', () {
    final farm = FarmState(items: [field('a', Crop.wheat, 14)]);
    expect(farm.reap('a'), same(farm));
    expect(farm.gatherAll(), same(farm));
  });

  test('ekili tarla hasada kadar değişmez', () {
    final farm = FarmState(
      level: 5,
      items: [
        field('empty', null, 0),
        field('fresh', Crop.wheat, 0),
        field('growing', Crop.wheat, 5),
      ],
    );
    Crop? after(String id) =>
        farm.sow(id, Crop.sunflower).fields.firstWhere((f) => f.id == id).crop;
    expect(after('empty'), Crop.sunflower);
    expect(after('fresh'), Crop.wheat);
    expect(after('growing'), Crop.wheat);
  });

  test('seviyesi yetmeyen tohum ekilmez', () {
    final farm = FarmState(items: [field('a', null, 0)]);
    expect(farm.sow('a', Crop.grape), same(farm));
    expect(farm.sow('a', Crop.wheat).fields.single.crop, Crop.wheat);
  });

  test('meyve: yalnızca dikili ve hazır ağaçtan', () {
    FarmItem tree(String id, int minutes, {bool stored = false}) => FarmItem(
      id: id,
      thing: FarmThing.tree,
      cell: stored ? null : const (1, 1),
      species: 'cam',
      seconds: minutes * 60,
    );
    final farm = FarmState(
      items: [tree('a', 60), tree('b', 59), tree('c', 60, stored: true)],
    );
    expect(farm.readyIds, {'a'});
    final after = farm.gather(Gathering.fruit);
    expect(after.coins, farm.coins + treeProduce.coins);
    expect(after.items.map((i) => i.seconds), [0, 59 * 60, 3600]);
  });

  test('süt: hazır her inek için coin, öbürleri kaldığı yerden', () {
    const farm = FarmState(
      cows: [
        FarmAnimal('a', 1800),
        FarmAnimal('b', 900),
        FarmAnimal('c', 1800),
      ],
    );
    final after = farm.gather(Gathering.milk);
    expect(after.coins, farm.coins + 2 * cowProduce.coins);
    expect(after.cows.map((c) => c.seconds), [0, 900, 0]);
    expect(farm.nearest(Gathering.eggs), isNull);
    expect(after.nearest(Gathering.milk), 900);
  });

  test('hazır mahsul hafifçe büyüyüp küçülür, arada dinlenir', () {
    final sizes = [for (var t = 0.0; t < 2.4; t += 0.02) ripePulse(t)];
    for (final s in sizes) {
      expect(s, inInclusiveRange(1, 1.13));
    }
    expect(sizes.where((s) => s > 1.08), isNotEmpty);
    expect(sizes.where((s) => s == 1).length, greaterThan(40));
  });
}
