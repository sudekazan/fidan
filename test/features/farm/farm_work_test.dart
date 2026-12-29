import 'package:fidan/core/rules/farm_rules.dart';
import 'package:fidan/features/farm/farm_model.dart';
import 'package:fidan/features/farm/farm_outlook.dart';
import 'package:fidan/features/farm/farm_motion.dart';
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

  test('60 dakika buğdayda 4 ürün; artan süre sıradakine kalır', () {
    final farm = FarmState(items: [field('a', Crop.wheat, 70)]);
    final after = farm.reap('a', resow: true);
    expect(after.coins, 4 * 3);
    expect(after.fields.single.seconds, 10 * 60);
    // Tarla boş kalsa da artan süre yeni ekilene geçer.
    final sown = farm.reap('a').sow('a', Crop.wheat);
    expect(sown.fields.single.seconds, 10 * 60);
    expect(farm.fields.single.growth, 1);
  });

  test('tek uzun seans, aynı süredeki kısa seanslar kadar kazandırır', () {
    FarmState run(int sessions, int minutes) {
      var farm = FarmState(
        items: [field('a', Crop.wheat, 0)],
        cows: const [FarmAnimal('cow_1')],
        hens: const [FarmAnimal('hen_1')],
      );
      for (var i = 0; i < sessions; i++) {
        farm = farm.grow(Duration(minutes: minutes)).gatherAll();
      }
      return farm;
    }

    expect(run(1, 60).coins, run(4, 15).coins);
    expect(run(1, 60).coins, 4 * 3 + 4 * 1 + 2 * 3);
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

  FarmItem tree(
    String id,
    int minutes, {
    bool stored = false,
    String species = 'cam',
  }) => FarmItem(
    id: id,
    thing: FarmThing.tree,
    cell: stored ? null : const (1, 1),
    species: species,
    seconds: minutes * 60,
  );

  test('meyve: her tür kendi coinini getirir', () {
    final farm = FarmState(
      items: [
        tree('a', 60),
        tree('b', 130, species: 'mese'),
        tree('c', 30, species: 'erguvan'),
      ],
    );
    final coins = farm.gather(Gathering.fruit, isPro: true).coins - farm.coins;
    expect(coins, (4 + 2 * 8) * 2);
    final now = farm.outlook.single;
    expect((now.ready, now.coins(), now.coins(isPro: true)), (3, 20, 40));
    // Bekleyenler sayılmaz: 30 dakikada yalnızca erguvan hazır olur.
    final later = farm.outlookAfter(const Duration(minutes: 30)).single;
    expect((later.ready, later.coins()), (1, 10));
  });

  test('meyve: yalnızca dikili ve hazır ağaçtan', () {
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
        FarmAnimal('c', 3900),
      ],
    );
    final after = farm.gather(Gathering.milk);
    expect(after.coins, farm.coins + 3 * cowProduce.coins);
    expect(after.cows.map((c) => c.seconds), [0, 900, 300]);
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
