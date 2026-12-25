import 'package:flutter/foundation.dart';

/// Ekin türleri (çiftlik planı 3).
enum Crop { wheat, sunflower, grape }

/// Ekili bir tarla. [growth] 0–1 arası; 1 olunca biçilebilir.
@immutable
class FarmField {
  const FarmField(this.crop, this.growth);
  final Crop crop;
  final double growth;

  bool get ready => growth >= 1;
}

/// Haritanın çizeceği çiftlik durumu.
@immutable
class FarmState {
  const FarmState({
    required this.fields,
    this.cows = 0,
    this.barnTier = 0,
    this.milkReady = false,
    this.hens = 0,
    this.coopTier = 0,
    this.eggsReady = false,
    this.trees = const [],
  });

  static const maxFields = 6;
  static const maxCows = 6;
  static const maxHens = 12;
  static const maxTrees = 12;

  /// Alınmış tarlalar; kalan yerler kilitli görünür.
  final List<FarmField> fields;
  final int cows;

  /// 0: henüz yok, 1–3: kat.
  final int barnTier;
  final bool milkReady;
  final int hens;
  final int coopTier;
  final bool eggsReady;

  /// Meyve bahçesindeki ağaçların tür kimlikleri.
  final List<String> trees;
}

/// Harita denemesinde gösterilen örnek durumlar.
enum FarmSample { start, middle, full }

FarmState sampleFarm(FarmSample sample) => switch (sample) {
  FarmSample.start => const FarmState(fields: [FarmField(Crop.wheat, 0.6)]),
  FarmSample.middle => const FarmState(
    fields: [
      FarmField(Crop.wheat, 1),
      FarmField(Crop.sunflower, 0.6),
      FarmField(Crop.wheat, 0.1),
    ],
    cows: 2,
    barnTier: 1,
    hens: 3,
    coopTier: 1,
    eggsReady: true,
    trees: ['cam', 'zeytin', 'cinar'],
  ),
  FarmSample.full => const FarmState(
    fields: [
      FarmField(Crop.wheat, 1),
      FarmField(Crop.wheat, 0.6),
      FarmField(Crop.sunflower, 1),
      FarmField(Crop.grape, 0.7),
      FarmField(Crop.grape, 1),
      FarmField(Crop.wheat, 1),
    ],
    cows: 6,
    barnTier: 3,
    milkReady: true,
    hens: 12,
    coopTier: 3,
    eggsReady: true,
    trees: [
      'kiraz',
      'zeytin',
      'cinar',
      'ihlamur',
      'erguvan',
      'cam',
      'sedir',
      'mese',
      'akcaagac',
      'manolya',
      'karlicam',
      'morsalkim',
    ],
  ),
};
