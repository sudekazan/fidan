import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../core/rules/farm_rules.dart';
import '../../core/theme/app_typography.dart';
import 'art/farm_palette.dart';
import 'farm_editing.dart';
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
    for (var k = 0; k < 290; k++) {
      final c = Offset(
        _world.left + r.nextDouble() * _world.width,
        _world.top + r.nextDouble() * _world.height,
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
  }

  /// Satın alınmamış parsel: koyu, bakımsız çayır. [next] ise sıradaki
  /// parseldir, biraz aydınlık görünür.
  void wild(FarmParcel parcel, {required bool next}) {
    final color = next ? FarmPalette.wildNext : FarmPalette.wild;
    final path = FarmLayout.outline(parcel);
    canvas
      ..drawPath(path, Paint()..color = color)
      // Köşeler yumuşasın, komşu parselle arada çizgi kalmasın.
      ..drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = 9
          ..color = color,
      );
  }

  /// Bakımsız çayırdaki ot öbekleri.
  void tufts(Iterable<Cell> cells) {
    final path = Path();
    for (final c in cells) {
      final r = math.Random(c.$1 * 131 + c.$2 * 17 + 5000);
      if (r.nextDouble() > 0.45) continue;
      final p =
          FarmLayout.cellCenter(c) +
          Offset(r.nextDouble() * 24 - 12, r.nextDouble() * 12 - 6);
      path
        ..moveTo(p.dx - 2, p.dy)
        ..lineTo(p.dx - 6, p.dy - 7)
        ..moveTo(p.dx, p.dy)
        ..lineTo(p.dx, p.dy - 10)
        ..moveTo(p.dx + 2, p.dy)
        ..lineTo(p.dx + 6, p.dy - 7);
    }
    _stroke(path, FarmPalette.tuft, 2);
  }

  /// Satılmamış parsellerin arasındaki çitler, arkadan öne.
  void parcelFences(List<(Offset, Offset)> edges) {
    edges.sort((a, b) => (a.$1.dy + a.$2.dy).compareTo(b.$1.dy + b.$2.dy));
    final starts = {for (final e in edges) e.$1};
    for (final (a, b) in edges) {
      paintParcelFence(canvas, a, b, endPost: !starts.contains(b));
    }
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
      FarmLayout.farShore(730),
      Paint()..color = FarmPalette.bank,
    );
    canvas.drawPath(
      FarmLayout.farShore(742),
      Paint()..color = FarmPalette.grass,
    );
    final r = math.Random(9);
    for (var k = 0; k < 64; k++) {
      final c = Offset(
        _world.left + r.nextDouble() * _world.width,
        985 + r.nextDouble() * (_world.bottom - 985),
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

  /// Karşı kıyıya geçit; oradaki ilk parselle birlikte kurulur.
  void bridge() {
    const top = 792.0;
    final bottom = FarmLayout.shoreAt(227) + FarmLayout.riverWidth + 6;
    canvas.drawRect(
      Rect.fromLTRB(204, top, 250, bottom),
      Paint()..color = FarmPalette.plank,
    );
    final line = Paint()
      ..color = FarmPalette.plankLine
      ..strokeWidth = 2.2;
    for (var y = top + 11; y < bottom; y += 11) {
      canvas.drawLine(Offset(204, y), Offset(250, y), line);
    }
    for (final x in const [204.0, 250.0]) {
      canvas.drawLine(
        Offset(x, 744),
        Offset(x, bottom),
        Paint()
          ..color = FarmPalette.plankLine
          ..strokeWidth = 5,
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

  /// Kullanıcının kareleri; yalnızca düzenlerken görünür.
  void grid(Set<FarmParcel> owned) {
    final lines = Path();
    for (final MapEntry(:key, :value) in FarmLayout.land.entries) {
      if (!owned.contains(value)) continue;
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

  /// Satılık parselin tabelası: üstünde yalnızca coin durur, fiyatı dokununca
  /// görünür. Seviye yetmiyorsa [level] yazar.
  void sign(Offset at, {String? level}) {
    final forSale = level == null;
    final text = TextPainter(
      text: TextSpan(
        text: level ?? '',
        style: AppTypography.small.copyWith(
          fontSize: 16,
          height: 1.2,
          fontWeight: FontWeight.w800,
          color: FarmPalette.signText,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    final board = Rect.fromCenter(
      center: at - const Offset(0, 30),
      width: forSale ? 40 : text.width + 24,
      height: 32,
    );
    _oval(at, 16, 5, FarmPalette.shadow.withValues(alpha: 0.18));
    canvas.drawLine(
      Offset(at.dx, board.bottom),
      at,
      Paint()
        ..color = FarmPalette.signEdge
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round,
    );
    final box = RRect.fromRectAndRadius(board, const Radius.circular(9));
    canvas
      ..drawRRect(
        box,
        Paint()..color = forSale ? FarmPalette.signOpen : FarmPalette.signBoard,
      )
      ..drawRRect(
        box,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = FarmPalette.signEdge,
      );
    if (forSale) {
      final c = board.center;
      _oval(c, 8, 8, FarmPalette.bubbleRing);
      _oval(c, 5, 5, FarmPalette.pollen);
    }
    text
      ..paint(
        canvas,
        Offset(board.left + 12, board.center.dy - text.height / 2),
      )
      ..dispose();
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

/// Parsel çitinin bir karelik parçası: kalın, koyu kazıklar ve tek sıra
/// kiriş. Ağılın ince, açık renk çitiyle karışmaz.
void paintParcelFence(
  Canvas canvas,
  Offset a,
  Offset b, {
  required bool endPost,
}) {
  const lift = Offset(0, 9);
  canvas.drawLine(
    a - lift,
    b - lift,
    Paint()
      ..color = FarmPalette.parcelRail
      ..strokeWidth = 4.5,
  );
  final post = Paint()
    ..color = FarmPalette.parcelPost
    ..strokeWidth = 7
    ..strokeCap = StrokeCap.round;
  final top = Paint()..color = FarmPalette.parcelTop;
  for (final p in [a, if (endPost) b]) {
    canvas
      ..drawLine(p - const Offset(0, 1), p - const Offset(0, 14), post)
      ..drawOval(
        Rect.fromCenter(
          center: p - const Offset(0, 15.5),
          width: 6,
          height: 3.6,
        ),
        top,
      );
  }
}

/// Satılmamış arazi, tarlalar ve öbür kıpırdamayan zemin.
ui.Picture recordLayer(FarmState farm, {bool editing = false, String? lifted}) {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final ground = FarmGround(canvas);
  final locked = [
    for (final p in FarmParcel.values)
      if (!farm.parcels.contains(p)) p,
  ];
  for (final zone in FarmZone.values) {
    final here = locked.where((p) => p.zone == zone);
    if (here.isEmpty) continue;
    canvas
      ..save()
      ..clipPath(FarmLayout.shore(zone));
    for (final p in here) {
      ground.wild(p, next: farm.reaches(p));
    }
    canvas.restore();
  }
  ground.tufts([
    for (final e in FarmLayout.land.entries)
      if (!farm.parcels.contains(e.value)) e.key,
  ]);
  // İki yanı da satılmamış çitlerin önünde ya da arkasında bir şey duramaz;
  // her karede yeniden sıralanmasınlar diye zemine çizilir.
  ground.parcelFences([
    for (final e in FarmLayout.borders)
      if (!farm.parcels.contains(e.$3) && !farm.parcels.contains(e.$4))
        (e.$1, e.$2),
  ]);
  if (farm.parcels.contains(FarmParcel.far1)) ground.bridge();
  if (editing) ground.grid(farm.parcels);
  for (final item in farm.placed) {
    item.id == lifted ? ground.origin(item) : ground.item(item);
  }
  return recorder.endRecording();
}
