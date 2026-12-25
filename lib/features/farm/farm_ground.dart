import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../core/rules/farm_rules.dart';
import '../../core/theme/app_typography.dart';
import 'art/farm_palette.dart';
import 'farm_layout.dart';
import 'farm_model.dart';

/// Hiç değişmeyen arazi: çimen, dere, yol, çiçekler.
ui.Picture recordTerrain() {
  final recorder = ui.PictureRecorder();
  FarmGround(Canvas(recorder))
    ..grass()
    ..stream()
    ..road()
    ..flowers();
  return recorder.endRecording();
}

/// Zemine ait parçaları çizer: arazi, toprak, çit içleri, gölgeler.
class FarmGround {
  FarmGround(this.canvas);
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
    canvas.drawPath(FarmLayout.stream(742), Paint()..color = FarmPalette.bank);
    canvas.drawPath(
      FarmLayout.stream(756),
      Paint()..color = FarmPalette.waterDeep,
    );
    canvas.drawPath(FarmLayout.stream(774), Paint()..color = FarmPalette.water);

    // Karşı kıyı.
    canvas.drawPath(
      FarmLayout.farShore(958),
      Paint()..color = FarmPalette.bank,
    );
    canvas.drawPath(
      FarmLayout.farShore(970),
      Paint()..color = FarmPalette.grass,
    );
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

  void road() {
    _stroke(FarmLayout.road, FarmPalette.roadEdge, 30);
    _stroke(FarmLayout.road, FarmPalette.road, 24);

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

  /// Nesnenin yere ait parçası; üstündekilerden önce çizilir.
  void item(FarmItem item) {
    final c = FarmLayout.center(item);
    final shadow = FarmPalette.shadow.withValues(alpha: 0.16);
    switch (item.thing) {
      case FarmThing.field:
        soil(c);
      case FarmThing.cowPen || FarmThing.henPen:
        canvas.drawPath(
          FarmLayout.diamond(c, FarmLayout.halfOf(item.thing)),
          Paint()..color = FarmPalette.penGrass,
        );
      case FarmThing.house:
        _oval(c + const Offset(4, 4), 57, 22, shadow);
      case FarmThing.barn:
        _oval(c + FarmLayout.barnShift + const Offset(6, 8), 56, 20, shadow);
        _oval(c + FarmLayout.siloShift, 17, 8, shadow);
      case FarmThing.board:
        _oval(c + const Offset(0, 4), 21, 6, shadow);
      default:
        break;
    }
  }

  /// Kenarları olan, saban izli toprak.
  void soil(Offset c) {
    final half = FarmLayout.halfOf(FarmThing.field);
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

  /// Açık bölgelerin kareleri; yalnızca düzenlerken görünür.
  void grid(Set<FarmRegion> regions) {
    final lines = Path();
    for (final MapEntry(:key, :value) in FarmLayout.land.entries) {
      if (!regions.contains(value)) continue;
      lines.addPath(FarmLayout.footprint(FarmThing.path, key), Offset.zero);
    }
    canvas.drawPath(
      lines,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = FarmPalette.grid.withValues(alpha: 0.38),
    );
  }

  /// Nesnenin duracağı alan: uygun ya da dolu.
  void spot(FarmItem item, {required bool fits}) {
    final path = FarmLayout.footprint(item.thing, item.cell!);
    canvas.drawPath(
      path,
      Paint()
        ..color = (fits ? FarmPalette.fits : FarmPalette.blocked).withValues(
          alpha: 0.85,
        ),
    );
    _stroke(path, FarmPalette.grid, 3);
  }

  /// Taşınan nesnenin eski yeri.
  void origin(FarmItem item) => dashed(
    FarmLayout.footprint(item.thing, item.cell!),
    FarmPalette.grid,
    2.2,
  );

  void dashed(Path path, Color color, double width) {
    for (final m in path.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 16) {
        _stroke(
          m.extractPath(d, math.min(d + 8, m.length)),
          color.withValues(alpha: 0.85),
          width,
        );
      }
    }
  }

  /// Kilitli bölgenin sisi. Açılabilecek bölge parlak görünür.
  void fog(FarmRegion region, {required bool openable}) {
    final path = FarmLayout.regionPaths[region]!;
    canvas.drawPath(
      path,
      Paint()
        ..color = openable
            ? FarmPalette.openable.withValues(alpha: 0.4)
            : FarmPalette.fog.withValues(alpha: 0.5),
    );
    dashed(path, FarmPalette.fogLine, 3);
  }

  /// Bölgenin tabelası: adı ve açılma koşulu.
  void sign(Offset at, String title, String subtitle, {required bool open}) {
    TextPainter text(String s, double size, Color color, double width) =>
        TextPainter(
          text: TextSpan(
            text: s,
            style: AppTypography.small.copyWith(
              fontSize: size,
              height: 1.2,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          textDirection: TextDirection.ltr,
          maxLines: 1,
          ellipsis: '…',
        )..layout(maxWidth: width);
    final a = text(title, 17, FarmPalette.signText, 170);
    final b = text(subtitle, 14, FarmPalette.signSubtext, 170);
    final width = math.max(math.max(a.width, b.width) + 36, 120.0);
    final board = Rect.fromCenter(center: at, width: width, height: 56);
    for (final x in [board.left + 26, board.right - 26]) {
      canvas.drawLine(
        Offset(x, board.bottom),
        Offset(x, board.bottom + 20),
        Paint()
          ..color = FarmPalette.signEdge
          ..strokeWidth = 8
          ..strokeCap = StrokeCap.round,
      );
    }
    final box = RRect.fromRectAndRadius(board, const Radius.circular(12));
    canvas
      ..drawRRect(
        box,
        Paint()..color = open ? FarmPalette.signOpen : FarmPalette.signBoard,
      )
      ..drawRRect(
        box,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..color = FarmPalette.signEdge,
      );
    a.paint(canvas, Offset(at.dx - a.width / 2, board.top + 7));
    b.paint(canvas, Offset(at.dx - b.width / 2, board.top + 30));
    a.dispose();
    b.dispose();
  }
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
