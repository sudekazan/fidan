import 'dart:ui';

import '../../core/rules/farm_rules.dart';
import 'farm_editing.dart';
import 'farm_model.dart';

/// Harita denemesinde gösterilen örnek durumlar.
enum FarmSample { start, middle, full }

const _fieldSpots = [
  Offset(60, 322),
  Offset(106, 347),
  Offset(152, 372),
  Offset(14, 347),
  Offset(60, 372),
  Offset(106, 397),
];

FarmState sampleFarm(FarmSample sample) {
  var farm = switch (sample) {
    FarmSample.start => const FarmState(coins: 5),
    FarmSample.middle => const FarmState(
      cows: 2,
      barnTier: 1,
      hens: 3,
      coopTier: 1,
      eggsReady: true,
      level: 8,
      coins: 600,
    ),
    FarmSample.full => const FarmState(
      cows: 8,
      barnTier: 3,
      milkReady: true,
      hens: 8,
      coopTier: 3,
      eggsReady: true,
      level: 14,
      coins: 5000,
    ),
  };

  void add(FarmItem item, Offset near) =>
      farm = farm.put(farm.placeNear(item, near)!);
  void thing(FarmThing t, Offset near) => add(farm.newItem(t), near);

  thing(FarmThing.house, const Offset(92, 236));
  thing(FarmThing.board, const Offset(172, 652));
  final crops = switch (sample) {
    FarmSample.start => const [(Crop.wheat, 0.6)],
    FarmSample.middle => const [
      (Crop.wheat, 1.0),
      (Crop.sunflower, 0.6),
      (Crop.wheat, 0.1),
    ],
    FarmSample.full => const [
      (Crop.wheat, 1.0),
      (Crop.wheat, 0.6),
      (Crop.sunflower, 1.0),
      (Crop.grape, 0.7),
      (Crop.grape, 1.0),
      (Crop.wheat, 1.0),
    ],
  };
  for (final (k, (crop, growth)) in crops.indexed) {
    add(
      FarmItem(
        id: 'field_${k + 1}',
        thing: FarmThing.field,
        crop: crop,
        growth: growth,
      ),
      _fieldSpots[k],
    );
  }
  if (farm.barnTier > 0) {
    thing(FarmThing.barn, const Offset(292, 240));
    thing(FarmThing.cowPen, const Offset(364, 378));
    thing(FarmThing.bale, const Offset(266, 318));
  }
  if (farm.coopTier > 0) thing(FarmThing.henPen, const Offset(348, 526));

  final trees = switch (sample) {
    FarmSample.start => const <String>[],
    FarmSample.middle => const ['cam', 'zeytin', 'cinar'],
    FarmSample.full => const [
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
  };
  for (final (k, id) in trees.indexed) {
    final col = k % 4, row = k ~/ 4;
    add(
      FarmItem(id: 'tree_$id', thing: FarmThing.tree, species: id),
      Offset(164 - col * 58 - (row.isOdd ? 28 : 0), 512 + row * 42),
    );
  }
  if (sample == FarmSample.full) {
    thing(FarmThing.lantern, const Offset(258, 640));
    thing(FarmThing.bench, const Offset(290, 630));
    thing(FarmThing.flowerBed, const Offset(322, 640));
    thing(FarmThing.well, const Offset(150, 290));
    // Denemek için depoda birkaç süs.
    for (final t in const [
      FarmThing.bench,
      FarmThing.lantern,
      FarmThing.lantern,
      FarmThing.fence,
      FarmThing.fence,
      FarmThing.fence,
      FarmThing.scarecrow,
      FarmThing.windmill,
    ]) {
      farm = farm.put(farm.newItem(t));
    }
  }
  return farm;
}
