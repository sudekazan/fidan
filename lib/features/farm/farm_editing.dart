import 'dart:ui';

import '../../core/rules/farm_rules.dart';
import 'farm_layout.dart';
import 'farm_model.dart';

/// Bir parsel neden alınamıyor?
enum ParcelLock {
  /// Karşı kıyı için önce yukarıdaki parsellerin tamamı alınmalı.
  upper,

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

  /// İki cihazın çiftliği birleşince üst üste gelenleri ayırır: süs ve ağaç
  /// depoya, öbürleri en yakın boş yere gider. Sorun yoksa kendisini döndürür.
  FarmState settled() {
    var farm = this;
    final taken = <Cell>{};
    for (final storable in [false, true]) {
      for (final item in placed.where((i) => i.thing.storable == storable)) {
        var at = item;
        if (!_free(item, taken)) {
          at = storable
              ? item.at(null)
              : farm.placeNear(item, FarmLayout.center(item)) ?? item;
          farm = farm.put(at);
        }
        taken.addAll(at.cells);
      }
    }
    return farm;
  }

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
  FarmState buy(FarmItem decor) => canAfford(decor.thing)
      ? put(decor).copyWith(coins: coins - decor.thing.price!)
      : this;

  bool get _ownsUpper =>
      FarmParcel.values.every((p) => !p.isUpper || parcels.contains(p));

  /// Sırası gelmiş, kullanıcının arazisine bitişik parsel mi? Yalnızca
  /// bunların tabelası görünür.
  bool reaches(FarmParcel p) =>
      !parcels.contains(p) &&
      FarmLayout.neighbors[p]!.any(parcels.contains) &&
      (p.zone != FarmZone.farBank || _ownsUpper);

  ParcelLock? lockOf(FarmParcel p) => p.zone == FarmZone.farBank && !_ownsUpper
      ? ParcelLock.upper
      : !reaches(p)
      ? ParcelLock.neighbor
      : level < parcelLevel
      ? ParcelLock.level
      : coins < p.price
      ? ParcelLock.coins
      : null;

  /// Parseli satın alır; arazi genişler.
  FarmState buyParcel(FarmParcel p) => lockOf(p) != null
      ? this
      : copyWith(parcels: {...parcels, p}, coins: coins - p.price);
}
