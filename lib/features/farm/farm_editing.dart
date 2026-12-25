import 'dart:math' as math;
import 'dart:ui';

import '../../core/rules/farm_rules.dart';
import 'farm_layout.dart';
import 'farm_model.dart';

/// Bir bölge neden açılamıyor?
enum RegionLock { level, coins }

/// Yerleştirme, depo, süs alma ve bölge açma. Hepsi yeni durum döndürür.
extension FarmEditing on FarmState {
  Set<Cell> _taken(FarmItem item) => {
    for (final other in placed)
      if (other.id != item.id) ...other.cells,
  };

  bool _free(FarmItem item, Set<Cell> taken) =>
      item.cell != null &&
      item.cells.every(
        (c) => regions.contains(FarmLayout.land[c]) && !taken.contains(c),
      );

  /// [item] şu anki yerinde durabilir mi: kara, açık bölge, boş yer.
  bool fits(FarmItem item) => _free(item, _taken(item));

  /// [near] noktasına en yakın boş yer; yoksa null.
  FarmItem? placeNear(FarmItem item, Offset near) {
    double distance(Cell c) =>
        (FarmLayout.centerOf(item.thing, c) - near).distanceSquared;
    final cells = FarmLayout.land.keys.toList()
      ..sort((a, b) => distance(a).compareTo(distance(b)));
    final taken = _taken(item);
    for (final c in cells) {
      final moved = item.at(c);
      if (_free(moved, taken)) return moved;
    }
    return null;
  }

  /// Nesneyi yeni yeriyle kaydeder; yoksa ekler.
  FarmState put(FarmItem item) {
    final exists = items.any((i) => i.id == item.id);
    return copyWith(
      items: exists
          ? [for (final i in items) i.id == item.id ? item : i]
          : [...items, item],
    );
  }

  FarmState store(FarmItem item) =>
      item.thing.storable ? put(item.at(null)) : this;

  bool canAfford(FarmThing decor) => coins >= decor.price!;

  /// Kimliği `fence_3` gibi olan, henüz yeri olmayan nesne.
  FarmItem newItem(FarmThing thing) {
    var n = 1;
    while (items.any((i) => i.id == '${thing.name}_$n')) {
      n++;
    }
    return FarmItem(id: '${thing.name}_$n', thing: thing);
  }

  /// Yeri seçilen süsü satın alır.
  FarmState buy(FarmItem decor) =>
      put(decor).copyWith(coins: coins - decor.thing.price!);

  RegionLock? lockOf(FarmRegion r) => level < r.level
      ? RegionLock.level
      : coins < r.price
      ? RegionLock.coins
      : null;

  /// Bölgeyi açar; oradaki ağaçlar kullanıcının olur.
  FarmState open(FarmRegion r) => regions.contains(r)
      ? this
      : copyWith(
          regions: {...regions, r},
          coins: coins - r.price,
          items: [...items, ...wildTrees[r]!],
        );
}

/// Her bölgenin yabani ağaçları. Yerleri sabit tohumdan gelir.
final Map<FarmRegion, List<FarmItem>> wildTrees = () {
  const species = ['cam', 'mese', 'sedir', 'cam', 'ihlamur', 'cinar'];
  final r = math.Random(11);
  final out = {for (final x in FarmRegion.values) x: <FarmItem>[]};
  for (final MapEntry(key: cell, value: region) in FarmLayout.land.entries) {
    if (cell.$1.isOdd || cell.$2.isOdd) continue;
    final density = switch (region) {
      FarmRegion.home => 0.0,
      FarmRegion.leftMeadow || FarmRegion.rightMeadow => 0.42,
      FarmRegion.forestEdge => 0.75,
      FarmRegion.deepForest => 0.9,
      FarmRegion.farBank => 0.5,
    };
    if (r.nextDouble() >= density) continue;
    // Taç bölgenin dışına taşarsa sisin kenarında ağaç ikiye bölünür.
    final p = FarmLayout.cellCenter(cell);
    final crown = [
      const Offset(-28, 0),
      const Offset(28, 0),
      if (region == FarmRegion.farBank) const Offset(0, -44),
    ];
    if (crown.any((d) {
      final q = p + d;
      return FarmLayout.world.contains(q) && FarmLayout.regionAt(q) != region;
    })) {
      continue;
    }
    out[region]!.add(
      FarmItem(
        id: 'wild_${cell.$1}_${cell.$2}',
        thing: FarmThing.tree,
        cell: cell,
        species: species[r.nextInt(species.length)],
      ),
    );
  }
  return out;
}();
