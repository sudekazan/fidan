import 'package:flutter/foundation.dart';

import '../../core/rules/farm_rules.dart';

export '../../core/rules/farm_rules.dart' show Crop;

/// Haritadaki kare: (i sağ-aşağı, j sol-aşağı).
typedef Cell = (int, int);

/// Haritadaki ya da depodaki bir nesne.
@immutable
class FarmItem {
  const FarmItem({
    required this.id,
    required this.thing,
    this.cell,
    this.flipped = false,
    this.species,
    this.crop,
    this.seconds = 0,
  });

  final String id;
  final FarmThing thing;

  /// Kapladığı alanın en arkadaki karesi; depodaysa boş.
  final Cell? cell;
  final bool flipped;

  /// Yalnızca ağaçta: tür kimliği.
  final String? species;

  /// Yalnızca tarlada: ekili ürün. Boşsa tarla ekilmeyi bekler.
  final Crop? crop;

  /// Tarlada ve ağaçta biriken odak süresi. Ürün hazır olunca durmaz:
  /// artanı sıradaki ürünündür.
  final int seconds;

  /// Ne üretiyor? Süs, boş tarla ve depodaki ağaç bir şey üretmez.
  Produce? get produce => switch (thing) {
    FarmThing.field => crop?.produce,
    FarmThing.tree when cell != null => treeProduceOf(species),
    _ => null,
  };

  /// 0–1 arası büyüme.
  double get growth => switch (produce) {
    final p? => (seconds / p.seconds).clamp(0, 1).toDouble(),
    null => 0,
  };

  bool get ready => batches > 0;

  /// Toplanmayı bekleyen ürün sayısı.
  int get batches => switch (produce) {
    final p? => batchesOf(seconds, p),
    null => 0,
  };

  /// Kapladığı kareler.
  Iterable<Cell> get cells sync* {
    final at = cell;
    if (at == null) return;
    for (var i = 0; i < thing.width; i++) {
      for (var j = 0; j < thing.height; j++) {
        yield (at.$1 + i, at.$2 + j);
      }
    }
  }

  FarmItem at(Cell? cell) => _copy(cell, flipped, crop, seconds);
  FarmItem flip() => _copy(cell, !flipped, crop, seconds);
  FarmItem grown(int seconds) => _copy(cell, flipped, crop, seconds);

  /// Tarlaya [crop] ekilir; null ise tarla boşalır. [seconds] önceki
  /// üründen artan süredir.
  FarmItem sown(Crop? crop, int seconds) => _copy(cell, flipped, crop, seconds);

  FarmItem _copy(Cell? cell, bool flipped, Crop? crop, int seconds) => FarmItem(
    id: id,
    thing: thing,
    cell: cell,
    flipped: flipped,
    species: species,
    crop: crop,
    seconds: seconds,
  );
}

/// Bir inek ya da tavuk ve üründe biriken odak süresi.
@immutable
class FarmAnimal {
  const FarmAnimal(this.id, [this.seconds = 0]);
  final String id;
  final int seconds;
}

/// Haritanın çizeceği çiftlik durumu.
@immutable
class FarmState {
  const FarmState({
    this.items = const [],
    this.cows = const [],
    this.barnTier = 0,
    this.hens = const [],
    this.coopTier = 0,
    this.parcels = const {FarmParcel.home},
    this.openSpecies = const {},
    this.level = 1,
    this.coins = 0,
  });

  /// Haritadaki ve depodaki her şey. Hayvanlar ağıl ve kümesle gelir.
  final List<FarmItem> items;
  final List<FarmAnimal> cows;

  /// 0: henüz yok, 1–3: kat.
  final int barnTier;
  final List<FarmAnimal> hens;
  final int coopTier;

  /// Kullanıcının parselleri.
  final Set<FarmParcel> parcels;

  /// Coin'i daha önce ödenmiş ağaç türleri; çiftliğe ücretsiz dikilir.
  final Set<String> openSpecies;
  final int level;
  final int coins;

  Iterable<FarmItem> get placed => items.where((i) => i.cell != null);
  Iterable<FarmItem> get stored => items.where((i) => i.cell == null);

  FarmItem? first(FarmThing thing) =>
      placed.where((i) => i.thing == thing).firstOrNull;

  FarmState copyWith({
    List<FarmItem>? items,
    List<FarmAnimal>? cows,
    int? barnTier,
    List<FarmAnimal>? hens,
    int? coopTier,
    Set<FarmParcel>? parcels,
    Set<String>? openSpecies,
    int? coins,
  }) => FarmState(
    items: items ?? this.items,
    cows: cows ?? this.cows,
    barnTier: barnTier ?? this.barnTier,
    hens: hens ?? this.hens,
    coopTier: coopTier ?? this.coopTier,
    parcels: parcels ?? this.parcels,
    openSpecies: openSpecies ?? this.openSpecies,
    level: level,
    coins: coins ?? this.coins,
  );
}
