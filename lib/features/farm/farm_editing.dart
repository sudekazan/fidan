import 'dart:math' as math;
import 'dart:ui';

import '../../core/rules/farm_rules.dart';
import 'farm_layout.dart';
import 'farm_model.dart';

/// Bir parsel neden alınamıyor?
enum ParcelLock {
  /// Karşı kıyı için önce üstteki ormanın tamamı alınmalı.
  forest,

  /// Kullanıcının arazisine bitişik değil.
  neighbor,
  level,
  coins,
}

/// Yerleştirme, depo, süs ve parsel alma. Hepsi yeni durum döndürür.
extension FarmEditing on FarmState {
  Set<Cell> _taken(FarmItem item) => {
    for (final other in placed)
      if (other.id != item.id) ...other.cells,
  };

  bool _free(FarmItem item, Set<Cell> taken) =>
      item.cell != null &&
      item.cells.every(
        (c) => parcels.contains(FarmLayout.land[c]) && !taken.contains(c),
      );

  /// [item] şu anki yerinde durabilir mi: kara, kendi arazisi, boş yer.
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

  bool get _ownsForest =>
      FarmParcel.values.every((p) => !p.isForest || parcels.contains(p));

  /// Sıradaki parsel mi? Yalnızca bunların tabelası görünür.
  bool reaches(FarmParcel p) =>
      !parcels.contains(p) &&
      FarmLayout.neighbors[p]!.any(parcels.contains) &&
      (p.zone != FarmZone.farBank || _ownsForest);

  ParcelLock? lockOf(FarmParcel p) => p.zone == FarmZone.farBank && !_ownsForest
      ? ParcelLock.forest
      : !reaches(p)
      ? ParcelLock.neighbor
      : level < p.level
      ? ParcelLock.level
      : coins < p.price
      ? ParcelLock.coins
      : null;

  /// Parseli satın alır; oradaki ağaçlar kullanıcının olur.
  FarmState buyParcel(FarmParcel p) => lockOf(p) != null
      ? this
      : copyWith(
          parcels: {...parcels, p},
          coins: coins - p.price,
          items: [...items, ...wildTrees[p]!],
        );
}

/// Ağacın dibine göre tacının kenarları.
const _crown = [Offset(-20, -4), Offset(20, -4), Offset(0, -44)];

/// Her parselin yabani ağaçları. Yerleri sabit tohumdan gelir.
final Map<FarmParcel, List<FarmItem>> wildTrees = () {
  const species = ['cam', 'mese', 'sedir', 'cam', 'ihlamur', 'cinar'];
  final r = math.Random(11);
  final out = {for (final x in FarmParcel.values) x: <FarmItem>[]};
  for (final MapEntry(key: cell, value: parcel) in FarmLayout.land.entries) {
    if (cell.$1.isOdd || cell.$2.isOdd) continue;
    final density = switch (parcel.zone) {
      FarmZone.home => 0.0,
      FarmZone.leftMeadow || FarmZone.rightMeadow => 0.5,
      FarmZone.forestEdge => 0.8,
      FarmZone.deepForest => 0.95,
      FarmZone.farBank => 0.6,
    };
    if (r.nextDouble() >= density) continue;
    // Tabelanın önü açık kalsın.
    final d = FarmLayout.cellCenter(cell) - FarmLayout.signs[parcel]!;
    if (d.dx.abs() < 42 && d.dy > -14 && d.dy < 44) continue;
    // Tacı ilk arazinin ya da köprü çıkışının üstüne binmesin.
    final p = FarmLayout.cellCenter(cell);
    if (_crown.any((c) => FarmLayout.parcelAt(p + c) == FarmParcel.home) ||
        FarmLayout.landing.contains(p)) {
      continue;
    }
    out[parcel]!.add(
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
