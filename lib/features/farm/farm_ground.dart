import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'art/farm_palette.dart';
import 'farm_layout.dart';
import 'farm_model.dart';

/// Hareket etmeyen zemin: çimen, dere, yol, toprak, çit içleri.
/// Çiftlik değişince bir kez kaydedilir, her karede aynı kayıt basılır.
ui.Picture recordGround(FarmState farm) {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final p = _GroundPainter(canvas);
  p
    ..grass()
    ..stream()
    ..roads()
    ..flowers()
    ..buildingShadows(farm);
  for (var k = 0; k < FarmState.maxFields; k++) {
    k < farm.fields.length ? p.soil(FarmLayout.field(k)) : p.lockedField(k);
  }
  farm.barnTier > 0
      ? p.pen(FarmLayout.cowPen, FarmLayout.cowPenHalf)
      : p.locked(FarmLayout.cowPen, FarmLayout.cowPenHalf);
  farm.coopTier > 0
      ? p.pen(FarmLayout.henPen, FarmLayout.henPenHalf)
      : p.locked(FarmLayout.henPen, FarmLayout.henPenHalf);
  return recorder.endRecording();
}

class _GroundPainter {
  _GroundPainter(this.canvas);
  final Canvas canvas;

  static const _world = FarmLayout.world;

  void _oval(Offset c, double rx, double ry, Color color) => canvas.drawOval(
    Rect.fromCenter(center: c, width: rx * 2, height: ry * 2),
    Paint()..color = color,
  );

  void _stroke(Path path, Color color, double width) => canvas.drawPath(
    path,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = width
      ..color = color,
  );

  void grass() {
    canvas.drawRect(_world, Paint()..color = FarmPalette.grass);
    final r = math.Random(4);
    for (var k = 0; k < 116; k++) {
      final c = Offset(
        _world.left + r.nextDouble() * _world.width,
        200 + r.nextDouble() * (_world.bottom - 200),
      );
      _oval(
        c,
        18 + r.nextDouble() * 28,
        8 + r.nextDouble() * 10,
        (k.isEven ? FarmPalette.grassLight : FarmPalette.grassDark).withValues(
          alpha: 0.55,
        ),
      );
    }
    // Orman kenarının koyu zemini.
    final floor = Path()
      ..moveTo(_world.left, _world.top)
      ..lineTo(_world.right, _world.top)
      ..lineTo(_world.right, 176)
      ..quadraticBezierTo(440, 150, 350, 146)
      ..quadraticBezierTo(240, 128, 150, 146)
      ..quadraticBezierTo(20, 164, _world.left, 200)
      ..close();
    canvas.drawPath(floor, Paint()..color = FarmPalette.forestFloor);
  }

  void stream() {
    Path band(double y) => Path()
      ..moveTo(_world.left, y + 46)
      ..quadraticBezierTo(-210, y + 50, -150, y + 14)
      ..cubicTo(-60, y - 40, 40, y + 34, 170, y)
      ..cubicTo(280, y - 28, 400, y + 60, 540, y - 6)
      ..quadraticBezierTo(600, y - 34, _world.right, y - 44)
      ..lineTo(_world.right, _world.bottom)
      ..lineTo(_world.left, _world.bottom)
      ..close();
    canvas.drawPath(band(742), Paint()..color = FarmPalette.bank);
    canvas.drawPath(band(756), Paint()..color = FarmPalette.waterDeep);
    canvas.drawPath(band(774), Paint()..color = FarmPalette.water);

    // Karşı kıyı.
    Path shore(double y) => Path()
      ..moveTo(_world.left, y + 6)
      ..cubicTo(-120, y - 40, 40, y + 34, 200, y)
      ..cubicTo(340, y - 30, 480, y + 36, _world.right, y - 14)
      ..lineTo(_world.right, _world.bottom)
      ..lineTo(_world.left, _world.bottom)
      ..close();
    canvas.drawPath(shore(958), Paint()..color = FarmPalette.bank);
    canvas.drawPath(shore(970), Paint()..color = FarmPalette.grass);
    final r = math.Random(9);
    for (var k = 0; k < 26; k++) {
      final c = Offset(
        _world.left + r.nextDouble() * _world.width,
        1022 + r.nextDouble() * (_world.bottom - 1022),
      );
      _oval(
        c,
        18 + r.nextDouble() * 26,
        7 + r.nextDouble() * 8,
        (k.isEven ? FarmPalette.grassLight : FarmPalette.grassDark).withValues(
          alpha: 0.55,
        ),
      );
    }
  }

  void roads() {
    final main = Path()
      ..moveTo(112, 238)
      ..cubicTo(160, 246, 206, 268, 216, 330)
      ..cubicTo(226, 392, 226, 430, 220, 486)
      ..cubicTo(212, 560, 206, 590, 214, 646)
      ..cubicTo(220, 688, 227, 710, 227, 744);
    final side = Path()
      ..moveTo(220, 486)
      ..quadraticBezierTo(224, 516, 262, 524)
      ..moveTo(209, 304)
      ..quadraticBezierTo(224, 264, 276, 262)
      ..moveTo(211, 622)
      ..quadraticBezierTo(210, 650, 176, 656);
    _stroke(main, FarmPalette.roadEdge, 30);
    _stroke(side, FarmPalette.roadEdge, 22);
    _stroke(side, FarmPalette.road, 16);
    _stroke(main, FarmPalette.road, 24);

    // İskele.
    canvas.drawPath(
      Path()..addPolygon(const [
        Offset(208, 738),
        Offset(246, 738),
        Offset(250, 800),
        Offset(204, 800),
      ], true),
      Paint()..color = FarmPalette.plank,
    );
    for (var k = 0; k < 5; k++) {
      final y = 748.0 + k * 11;
      canvas.drawLine(
        Offset(207 - k * 0.6, y),
        Offset(247 + k * 0.6, y),
        Paint()
          ..color = FarmPalette.plankLine
          ..strokeWidth = 2.2,
      );
    }
  }

  void flowers() {
    const spots = [
      Offset(156, 268),
      Offset(165, 274),
      Offset(24, 262),
      Offset(33, 268),
      Offset(250, 446),
      Offset(259, 452),
      Offset(140, 690),
      Offset(150, 696),
      Offset(128, 700),
      Offset(262, 598),
      Offset(24, 470),
      Offset(-70, 330),
      Offset(-61, 336),
      Offset(-100, 460),
      Offset(470, 300),
      Offset(479, 306),
      Offset(462, 470),
      Offset(490, 600),
      Offset(481, 606),
      Offset(360, 660),
      Offset(370, 655),
      Offset(-90, 676),
      Offset(300, 640),
      Offset(-190, 420),
      Offset(-182, 426),
      Offset(586, 380),
      Offset(594, 386),
      Offset(570, 640),
      Offset(30, 1010),
      Offset(38, 1016),
      Offset(300, 1004),
      Offset(520, 1012),
    ];
    for (var k = 0; k < spots.length; k++) {
      final s = spots[k];
      canvas.drawLine(
        s,
        s - const Offset(0, 5),
        Paint()
          ..color = FarmPalette.stem
          ..strokeWidth = 1.6,
      );
      final head = s - const Offset(0, 7);
      _oval(head, 3, 3, FarmPalette.flowers[k % FarmPalette.flowers.length]);
      _oval(head, 1.2, 1.2, FarmPalette.pollen);
    }
  }

  void buildingShadows(FarmState farm) {
    final color = FarmPalette.shadow.withValues(alpha: 0.16);
    _oval(FarmLayout.house + const Offset(4, 4), 57, 22, color);
    _oval(FarmLayout.board, 21, 6, color);
    if (farm.barnTier > 0) {
      _oval(FarmLayout.barn + const Offset(6, 8), 56, 20, color);
      _oval(FarmLayout.silo, 17, 8, color);
    }
  }

  /// Kenarları olan, saban izli toprak.
  void soil(Offset c) {
    const half = FarmLayout.fieldHalf;
    final u = half.width * 0.94, v = half.height * 0.94;
    const depth = 5.0;
    canvas
      ..drawPath(
        Path()..addPolygon([
          Offset(c.dx - u, c.dy),
          Offset(c.dx, c.dy + v),
          Offset(c.dx, c.dy + v + depth),
          Offset(c.dx - u, c.dy + depth),
        ], true),
        Paint()..color = FarmPalette.soilLeft,
      )
      ..drawPath(
        Path()..addPolygon([
          Offset(c.dx + u, c.dy),
          Offset(c.dx, c.dy + v),
          Offset(c.dx, c.dy + v + depth),
          Offset(c.dx + u, c.dy + depth),
        ], true),
        Paint()..color = FarmPalette.soilRight,
      )
      ..drawPath(
        FarmLayout.diamond(c, half, inset: 0.94),
        Paint()..color = FarmPalette.soilTop,
      );
    for (final t in const [0.125, 0.375, 0.625, 0.875]) {
      canvas.drawLine(
        FarmLayout.inDiamond(c, Size(u, v), 0.05, t),
        FarmLayout.inDiamond(c, Size(u, v), 0.95, t),
        Paint()
          ..color = FarmPalette.furrow
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  void lockedField(int index) =>
      locked(FarmLayout.field(index), FarmLayout.fieldHalf, inset: 0.9);

  /// Henüz açılmamış yer: koyu çimen ve kesik çizgi.
  void locked(Offset c, Size half, {double inset = 1}) {
    final path = FarmLayout.diamond(c, half, inset: inset);
    canvas.drawPath(
      path,
      Paint()..color = FarmPalette.locked.withValues(alpha: 0.45),
    );
    for (final m in path.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 14) {
        _stroke(
          m.extractPath(d, math.min(d + 6, m.length)),
          FarmPalette.lockedLine.withValues(alpha: 0.75),
          2.2,
        );
      }
    }
  }

  void pen(Offset c, Size half) => canvas.drawPath(
    FarmLayout.diamond(c, half),
    Paint()..color = FarmPalette.penGrass,
  );
}

/// Çitin arka ya da ön iki kenarı.
void paintFence(Canvas canvas, Offset c, Size half, {required bool front}) {
  final top = Offset(c.dx, c.dy - half.height);
  final right = Offset(c.dx + half.width, c.dy);
  final bottom = Offset(c.dx, c.dy + half.height);
  final left = Offset(c.dx - half.width, c.dy);
  final edges = front
      ? [(right, bottom), (bottom, left)]
      : [(left, top), (top, right)];
  final rail = Paint()
    ..color = FarmPalette.fenceRail
    ..strokeWidth = 3;
  final post = Paint()
    ..color = FarmPalette.fencePost
    ..strokeWidth = 4
    ..strokeCap = StrokeCap.round;
  for (final (a, b) in edges) {
    for (final lift in const [13.0, 7.0]) {
      canvas.drawLine(a - Offset(0, lift), b - Offset(0, lift), rail);
    }
    for (var k = 0; k <= 5; k++) {
      final p = Offset.lerp(a, b, k / 5)! + const Offset(0, 1);
      canvas.drawLine(p, p - const Offset(0, 18), post);
    }
  }
}
