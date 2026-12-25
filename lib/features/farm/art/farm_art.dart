import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../forest/art/art.dart';

/// Çiftlik çizimleri. Kaynakları `tool/farm_art.md` içinde.
enum FarmArt {
  cowTail,
  cowLegFar,
  cowLegNear,
  cowBody,
  cowHead,
  henLeg,
  henWhite,
  henBrown,
  barn,
  house,
  silo,
  coop,
  bale,
  board,
  wheatSprout,
  wheatGreen,
  wheatRipe,
  sunflower,
  vine,
  iconMilk,
  iconEgg,
  iconWheat,
  iconSunflower,
  iconGrapes,
  iconFruit,
  sickle,
  path,
  fence,
  flowerBed,
  bench,
  lantern,
  scarecrow,
  well,
  fountain,
  fountainJets,
  windmill,
  windmillSail,
}

/// Bir çizim ve kapladığı alan (orijin nesnenin yere bastığı nokta).
class FarmDrawing {
  const FarmDrawing(this.box, this.art);
  final Rect box;
  final ArtGroup art;
}

/// SVG'deki `rotate(a cx cy)`.
Path rotatedPath(Path path, double degrees, double cx, double cy) {
  final m = Matrix4.identity()
    ..translateByDouble(cx, cy, 0, 1)
    ..rotateZ(degrees * math.pi / 180)
    ..translateByDouble(-cx, -cy, 0, 1);
  return path.transform(m.storage);
}
