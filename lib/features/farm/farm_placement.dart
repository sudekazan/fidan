import 'dart:math' as math;
import 'dart:ui';

import '../../core/rules/farm_rules.dart';
import 'art/farm_art.dart';
import 'farm_animals.dart';
import 'farm_layout.dart';
import 'farm_model.dart';
import 'farm_tool.dart';
import 'farm_work.dart';

// Balonların, hayvanların ve nesne gövdelerinin haritadaki yerleri.

/// Balon: yeri, simgesi ve ait olduğu nesne. Aynı üründen kaç tane hazır
/// olursa olsun tek balon yeter.
typedef FarmBubble = ({Offset at, FarmArt icon, FarmItem item});

List<FarmBubble> bubblesOf(FarmState farm) {
  final ready = farm.readyIds;
  FarmItem? field(bool Function(FarmItem f) test) =>
      farm.fields.where((f) => f.cell != null && test(f)).firstOrNull;
  FarmItem? pen(FarmThing thing, List<FarmAnimal> animals) =>
      animals.any((a) => ready.contains(a.id)) ? farm.first(thing) : null;
  return [
    for (final crop in Crop.values)
      if (field((f) => f.ready && f.crop == crop) case final f?)
        (
          at: FarmLayout.center(f) - const Offset(0, 48),
          icon: iconOfCrop(crop),
          item: f,
        ),
    // Boş tarla ekilmeyi hatırlatır.
    if (field((f) => f.crop == null) case final f?)
      (
        at: FarmLayout.center(f) - const Offset(0, 30),
        icon: FarmArt.wheatSprout,
        item: f,
      ),
    if (pen(FarmThing.cowPen, farm.cows) case final p?)
      (
        at: FarmLayout.center(p) - const Offset(0, 82),
        icon: FarmArt.iconMilk,
        item: p,
      ),
    if (pen(FarmThing.henPen, farm.hens) case final p?)
      (
        at: FarmLayout.center(p) - const Offset(34, 62),
        icon: FarmArt.iconEgg,
        item: p,
      ),
    if (farm.placed
            .where((i) => i.thing == FarmThing.tree && i.ready)
            .firstOrNull
        case final tree?)
      (
        at: treeSpot(tree) - const Offset(0, 84),
        icon: FarmArt.iconFruit,
        item: tree,
      ),
  ];
}

/// Ağılında ya da kümesinde gezen hayvanlar. Çit yerinde durdukça [now]
/// kaldığı gibi gezer.
List<Wanderer> herdOf(
  FarmState farm,
  Iterable<FarmItem> items, {
  required bool cows,
  List<Wanderer> now = const [],
}) {
  final pen = cows ? FarmThing.cowPen : FarmThing.henPen;
  final count = cows ? farm.cows.length : farm.hens.length;
  final item = items.where((i) => i.thing == pen).firstOrNull;
  if (item == null) return const [];
  final center = FarmLayout.center(item);
  if (now.length == count && (count == 0 || now.first.pen == center)) {
    return now;
  }
  // Çitin kenarına değmesinler.
  final half = FarmLayout.halfOf(pen) * 0.92;
  return [
    for (var k = 0; k < count; k++)
      cows
          ? Wanderer(
              index: k,
              count: count,
              pen: center,
              half: half,
              period: 13 + k * 1.3,
              speed: 9,
              strideLength: 13,
              pecks: false,
            )
          : Wanderer(
              index: k,
              count: count,
              pen: center,
              half: half,
              period: 6 + (k * 0.7) % 3,
              speed: 17,
              strideLength: 7,
              pecks: true,
              backMargin: 0.38,
            ),
  ];
}

/// Nesnenin ortasına göre gövdesi: dokunma alanı ve düğmelerin yüksekliği.
Rect bodyOf(FarmThing thing) => switch (thing) {
  FarmThing.house => const Rect.fromLTRB(-52, -112, 54, 20),
  FarmThing.barn => const Rect.fromLTRB(-64, -108, 72, 30),
  FarmThing.board => const Rect.fromLTRB(-28, -48, 28, 8),
  FarmThing.tree => const Rect.fromLTRB(-24, -82, 24, 8),
  FarmThing.bench => const Rect.fromLTRB(-24, -34, 26, 8),
  FarmThing.lantern => const Rect.fromLTRB(-14, -66, 14, 6),
  FarmThing.scarecrow => const Rect.fromLTRB(-28, -68, 28, 6),
  FarmThing.well => const Rect.fromLTRB(-26, -66, 28, 14),
  FarmThing.fountain => const Rect.fromLTRB(-36, -54, 36, 20),
  FarmThing.windmill => const Rect.fromLTRB(-32, -112, 32, 16),
  FarmThing.cowPen => const Rect.fromLTRB(-20, -76, 20, 0),
  FarmThing.henPen => const Rect.fromLTRB(-20, -84, 54, 0),
  _ => const Rect.fromLTRB(-16, -26, 16, 6),
};

/// Ağaçlar kareye dizilmiş durmasın diye birkaç birim kaydırılır.
Offset treeSpot(FarmItem tree) {
  final (i, j) = tree.cell!;
  double h(int a) {
    final v = math.sin(i * 12.9898 + j * 78.233 + a * 37.7) * 43758.5453;
    return v - v.floorToDouble() - 0.5;
  }

  return FarmLayout.center(tree) + Offset(h(1) * 12, 3 + h(2) * 6);
}
