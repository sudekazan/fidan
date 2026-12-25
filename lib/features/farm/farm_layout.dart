import 'dart:math' as math;
import 'dart:ui';

import '../../core/rules/farm_rules.dart';
import 'farm_model.dart';

/// Çiftlik haritasının ölçüleri. Birim: taslaktaki piksel;
/// telefonda yakınlaştırma 1 iken 1 birim = 1 pt.
abstract final class FarmLayout {
  /// Kaydırılabilen dünya: çiftliğin dört yanında orman, çayır ve karşı kıyı.
  static const world = Rect.fromLTRB(-260, -130, 650, 1130);

  /// Açılışta görünen bölüm. Dünya bundan büyük olduğu için harita ilk
  /// andan itibaren her yöne kayar.
  static const frame = Rect.fromLTRB(-150, 30, 540, 930);

  /// Açılışta ekranın ortasına gelen nokta.
  static const home = Offset(203, 440);

  // ---------------------------------------------------------------- Kareler

  /// Bir karenin (eşkenar dörtgen) yarı ölçüleri.
  static const tile = Size(23, 12.5);

  /// (0, 0) karesinin arka köşesi.
  static const _origin = Offset(198, 434.5);

  static Offset _corner(double i, double j) =>
      _origin + Offset((i - j) * tile.width, (i + j) * tile.height);

  static Offset cellCenter(Cell c) => _corner(c.$1 + 0.5, c.$2 + 0.5);

  /// [thing] bu kareye konunca ortası nereye gelir?
  static Offset centerOf(FarmThing thing, Cell c) =>
      _corner(c.$1 + thing.width / 2, c.$2 + thing.height / 2);

  static Offset center(FarmItem item) => centerOf(item.thing, item.cell!);

  /// Ortası [p]'ye en yakın gelecek kare.
  static Cell snap(FarmThing thing, Offset p) {
    final d = p - _origin;
    final u = d.dx / tile.width, v = d.dy / tile.height;
    return (
      ((u + v) / 2 - thing.width / 2).round(),
      ((v - u) / 2 - thing.height / 2).round(),
    );
  }

  /// Nesnenin kapladığı alan.
  static Path footprint(FarmThing thing, Cell c) {
    final i = c.$1.toDouble(), j = c.$2.toDouble();
    return Path()..addPolygon([
      _corner(i, j),
      _corner(i + thing.width, j),
      _corner(i + thing.width, j + thing.height),
      _corner(i, j + thing.height),
    ], true);
  }

  static Size halfOf(FarmThing thing) =>
      Size(tile.width * thing.width, tile.height * thing.height);

  /// Ahır ve silosu tek nesnedir; ikisinin yeri alanın ortasına göre.
  static const barnShift = Offset(11.5, 6);
  static const siloShift = Offset(-44, -24);

  /// Kümesin çitin içindeki yeri.
  static const coopShift = Offset(26, -16);

  static Offset inDiamond(Offset center, Size half, double a, double b) =>
      Offset(
        center.dx + (a - b) * half.width,
        center.dy + (a + b - 1) * half.height,
      );

  static Path diamond(Offset c, Size half, {double inset = 1}) {
    final u = half.width * inset, v = half.height * inset;
    return Path()
      ..moveTo(c.dx, c.dy - v)
      ..lineTo(c.dx + u, c.dy)
      ..lineTo(c.dx, c.dy + v)
      ..lineTo(c.dx - u, c.dy)
      ..close();
  }

  // ---------------------------------------------------------------- Arazi

  /// Evden iskeleye inen, yeri sabit yol.
  static final road = Path()
    ..moveTo(112, 238)
    ..cubicTo(160, 246, 206, 268, 216, 330)
    ..cubicTo(226, 392, 226, 430, 220, 486)
    ..cubicTo(212, 560, 206, 590, 214, 646)
    ..cubicTo(220, 688, 227, 710, 227, 744);

  /// Derenin yakın kıyısından aşağısı.
  static Path stream(double y) => Path()
    ..moveTo(world.left, y + 46)
    ..quadraticBezierTo(-210, y + 50, -150, y + 14)
    ..cubicTo(-60, y - 40, 40, y + 34, 170, y)
    ..cubicTo(280, y - 28, 400, y + 60, 540, y - 6)
    ..quadraticBezierTo(600, y - 34, world.right, y - 44)
    ..lineTo(world.right, world.bottom)
    ..lineTo(world.left, world.bottom)
    ..close();

  /// Karşı kıyıdan aşağısı.
  static Path farShore(double y) => Path()
    ..moveTo(world.left, y + 6)
    ..cubicTo(-120, y - 40, 40, y + 34, 200, y)
    ..cubicTo(340, y - 30, 480, y + 36, world.right, y - 14)
    ..lineTo(world.right, world.bottom)
    ..lineTo(world.left, world.bottom)
    ..close();

  static const _forestTop = 30.0;
  static const _forestBottom = 176.0;
  static const _homeLeft = -70.0;
  static const _homeRight = 488.0;

  /// Bölgelerin sınırları.
  static final regionPaths = () {
    final water = stream(742);
    Path land(double left, double right) => Path.combine(
      PathOperation.difference,
      Path()..addRect(Rect.fromLTRB(left, _forestBottom, right, world.bottom)),
      water,
    );
    return {
      FarmRegion.home: land(_homeLeft, _homeRight),
      FarmRegion.leftMeadow: land(world.left, _homeLeft),
      FarmRegion.rightMeadow: land(_homeRight, world.right),
      FarmRegion.forestEdge: Path()
        ..addRect(
          Rect.fromLTRB(world.left, _forestTop, world.right, _forestBottom),
        ),
      FarmRegion.deepForest: Path()
        ..addRect(
          Rect.fromLTRB(world.left, world.top, world.right, _forestTop),
        ),
      FarmRegion.farBank: farShore(970),
    };
  }();

  /// Bölge tabelasının yeri.
  static Offset signOf(FarmRegion r) => switch (r) {
    FarmRegion.home => home,
    FarmRegion.leftMeadow => const Offset(-165, 470),
    FarmRegion.rightMeadow => const Offset(569, 440),
    FarmRegion.forestEdge => const Offset(172, 128),
    FarmRegion.deepForest => const Offset(190, -46),
    FarmRegion.farBank => const Offset(190, 1050),
  };

  static FarmRegion? regionAt(Offset p) {
    for (final e in regionPaths.entries) {
      if (e.value.contains(p)) return e.key;
    }
    return null;
  }

  /// Üzerine bir şey konabilen kareler ve bölgeleri. Dere, iskele ve yol
  /// boştur.
  static final Map<Cell, FarmRegion> land = () {
    final roadPoints = [
      for (final m in road.computeMetrics())
        for (var d = 0.0; d <= m.length; d += 8)
          m.getTangentForOffset(d)!.position,
    ];
    final inside = world.deflate(14);
    final out = <Cell, FarmRegion>{};
    for (var i = -50; i <= 50; i++) {
      for (var j = -50; j <= 50; j++) {
        final p = cellCenter((i, j));
        if (!inside.contains(p)) continue;
        // Kıyıya taşmasın diye karenin alt köşesi de karada olmalı.
        final region = regionAt(p);
        if (region == null) continue;
        if (region != FarmRegion.farBank &&
            regionAt(p + Offset(0, tile.height)) == null) {
          continue;
        }
        if (roadPoints.any((r) => (r - p).distance < 25)) continue;
        out[(i, j)] = region;
      }
    }
    return out;
  }();

  // ---------------------------------------------------------------- Ölçek

  static double _cover(Size viewport, Rect r) =>
      math.max(viewport.width / r.width, viewport.height / r.height);

  /// En uzak bakış. Dünyanın ekranı kapladığı ölçekten biraz büyük: tam
  /// kaplarsa bir yönde kayacak yer kalmaz.
  static double minScale(Size viewport) => _cover(viewport, world) * 1.2;

  static double homeScale(Size viewport) =>
      math.max(_cover(viewport, frame), minScale(viewport));
}
