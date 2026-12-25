import 'package:flutter/foundation.dart';

import '../../core/rules/farm_rules.dart';

/// Ekin türleri (çiftlik planı 3).
enum Crop { wheat, sunflower, grape }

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
    this.growth = 0,
  });

  final String id;
  final FarmThing thing;

  /// Kapladığı alanın en arkadaki karesi; depodaysa boş.
  final Cell? cell;
  final bool flipped;

  /// Yalnızca ağaçta: tür kimliği.
  final String? species;

  /// Yalnızca tarlada: ekili ürün ve 0–1 arası büyümesi.
  final Crop? crop;
  final double growth;

  bool get ready => crop != null && growth >= 1;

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

  FarmItem at(Cell? cell) => _copy(cell: cell, flipped: flipped);
  FarmItem flip() => _copy(cell: cell, flipped: !flipped);

  FarmItem _copy({required Cell? cell, required bool flipped}) => FarmItem(
    id: id,
    thing: thing,
    cell: cell,
    flipped: flipped,
    species: species,
    crop: crop,
    growth: growth,
  );
}

/// Haritanın çizeceği çiftlik durumu.
@immutable
class FarmState {
  const FarmState({
    this.items = const [],
    this.cows = 0,
    this.barnTier = 0,
    this.milkReady = false,
    this.hens = 0,
    this.coopTier = 0,
    this.eggsReady = false,
    this.parcels = const {FarmParcel.home},
    this.level = 1,
    this.coins = 0,
  });

  static const maxFields = 6;
  static const maxCows = 8;
  static const maxHens = 8;

  /// Haritadaki ve depodaki her şey. Hayvanlar ağıl ve kümesle gelir.
  final List<FarmItem> items;
  final int cows;

  /// 0: henüz yok, 1–3: kat.
  final int barnTier;
  final bool milkReady;
  final int hens;
  final int coopTier;
  final bool eggsReady;

  /// Kullanıcının parselleri.
  final Set<FarmParcel> parcels;
  final int level;
  final int coins;

  Iterable<FarmItem> get placed => items.where((i) => i.cell != null);
  Iterable<FarmItem> get stored => items.where((i) => i.cell == null);

  FarmItem? first(FarmThing thing) =>
      placed.where((i) => i.thing == thing).firstOrNull;

  FarmState copyWith({
    List<FarmItem>? items,
    Set<FarmParcel>? parcels,
    int? coins,
  }) => FarmState(
    items: items ?? this.items,
    cows: cows,
    barnTier: barnTier,
    milkReady: milkReady,
    hens: hens,
    coopTier: coopTier,
    eggsReady: eggsReady,
    parcels: parcels ?? this.parcels,
    level: level,
    coins: coins ?? this.coins,
  );
}
