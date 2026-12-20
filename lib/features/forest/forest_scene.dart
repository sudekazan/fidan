import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/motion.dart';
import '../../data/repositories/forest_repository.dart';
import 'art/art.dart';
import 'art/art_data.g.dart';
import 'art/forest_palette.dart';
import 'art/tree_art.dart';
import 'forest_model.dart';

/// Dönem türüne göre telefondaki karo yarı genişliği ve ağaç ölçeği (EK C).
({double hw, double scale}) _docSize(int baseGrid) => switch (baseGrid) {
  4 => (hw: 30, scale: 0.32),
  6 => (hw: 24, scale: 0.30),
  _ => (hw: 15, scale: 0.20),
};

/// İzometrik ızgara geometrisi.
class IsoGeometry {
  IsoGeometry({required this.n, required this.hw, required this.origin});

  /// Kullanılabilir alana sığan geometri. Ağaçlar arazinin üstüne taşar.
  factory IsoGeometry.fit(Size size, {required int n, required int baseGrid}) {
    final doc = _docSize(baseGrid);
    final k = 130 * doc.scale / doc.hw; // ağaç yüksekliği / hw
    final hw = math.min(
      doc.hw * baseGrid / n,
      math.min(size.width * 0.92 / (2 * n), size.height * 0.9 / (n + 0.7 + k)),
    );
    final total = hw * (n + 0.7 + k);
    final top = (size.height - total) / 2 + k * hw;
    return IsoGeometry(n: n, hw: hw, origin: Offset(size.width / 2, top))
      ..treeScale = doc.scale * hw / doc.hw;
  }

  final int n;
  final double hw;
  final Offset origin;
  double treeScale = 0.3;

  double get hh => hw / 2;
  double get thickness => hw * 0.7;
  double get left => origin.dx - n * hw;
  double get width => 2 * n * hw;

  Offset corner(double a, double b) =>
      Offset(origin.dx + (a - b) * hw, origin.dy + (a + b) * hh);

  Offset center(Tile t) => corner(t.i + 0.5, t.j + 0.5);
}

/// Ekrandaki bir canlının konumu (dokunma tepkisi için).
class _CreatureHit {
  const _CreatureHit(this.key, this.position);
  final String key;
  final Offset position;
}

/// Canlı izometrik orman: tek Ticker ile ağaçlar, rüzgâr, canlılar.
class ForestScene extends ConsumerStatefulWidget {
  const ForestScene({
    super.key,
    required this.data,
    required this.baseGrid,
    required this.night,
    this.interactive = true,
    this.dropTreeId,
    this.onTreeTap,
  });

  final ForestData data;
  final int baseGrid;

  /// Gece saatleri ya da koyu tema: sahne koyulaşır, ateşböcekleri çıkar.
  final bool night;

  /// Yıl görünümündeki küçük araziler hareketsiz ve dokunulmaz.
  final bool interactive;

  /// Ormana yeni eklenen ağaç: yerine düşer ve hafifçe zıplar (400 ms).
  final String? dropTreeId;
  final ValueChanged<ForestTree>? onTreeTap;

  @override
  ConsumerState<ForestScene> createState() => _ForestSceneState();
}

class _ForestSceneState extends ConsumerState<ForestScene>
    with TickerProviderStateMixin {
  late final Ticker _ticker;
  double _time = 0;
  Duration _last = Duration.zero;
  final _boost = <String, double>{};
  final _reactUntil = <String, double>{};
  List<_CreatureHit> _hits = const [];

  late final AnimationController _drop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 400),
    value: 1,
  );

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((elapsed) {
      final dt = (elapsed - _last).inMicroseconds / 1e6;
      _last = elapsed;
      setState(() {
        _time += dt;
        for (final e in _reactUntil.entries) {
          if (_time < e.value) _boost[e.key] = (_boost[e.key] ?? 0) + dt;
        }
      });
    });
    if (widget.dropTreeId != null) _drop.forward(from: 0);
  }

  @override
  void didUpdateWidget(ForestScene old) {
    super.didUpdateWidget(old);
    if (widget.dropTreeId != null && widget.dropTreeId != old.dropTreeId) {
      _drop.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _drop.dispose();
    super.dispose();
  }

  void _syncTicker(bool animate) {
    if (animate && !_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    } else if (!animate && _ticker.isActive) {
      _ticker.stop();
    }
  }

  void _onTap(Offset p, IsoGeometry g, ForestLayout layout) {
    for (final h in _hits) {
      if ((h.position - p).distance < 24) {
        _reactUntil[h.key] = _time + 1.2;
        return;
      }
    }
    final onTreeTap = widget.onTreeTap;
    if (onTreeTap == null) return;
    final trees = widget.data.trees;
    final order = List.generate(trees.length, (k) => k)
      ..sort(
        (a, b) => g
            .center(layout.treeTiles[b])
            .dy
            .compareTo(g.center(layout.treeTiles[a]).dy),
      );
    for (final k in order) {
      final c = g.center(layout.treeTiles[k]);
      final halfW = math.max(g.hw * 0.6, 40 * g.treeScale);
      final rect = Rect.fromLTRB(
        c.dx - halfW,
        c.dy - 125 * g.treeScale,
        c.dx + halfW,
        c.dy + g.hh * 0.6,
      );
      if (rect.contains(p)) {
        onTreeTap(trees[k]);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduce = context.reduceMotion;
    final animate =
        widget.interactive && !reduce && ref.watch(motionAllowedProvider);
    _syncTicker(animate);
    final data = widget.data;
    final layout = ForestLayout.compute(
      trees: data.trees.length,
      liveTrees: data.liveTrees,
      baseGrid: widget.baseGrid,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final g = IsoGeometry.fit(size, n: layout.n, baseGrid: widget.baseGrid);
        final painter = _ForestPainter(
          data: data,
          layout: layout,
          geometry: g,
          time: _time,
          animate: animate,
          showCreatures: widget.interactive,
          night: widget.night,
          boost: Map.of(_boost),
          drop: _drop.value,
          dropTreeId: widget.dropTreeId,
          onHits: (h) => _hits = h,
        );
        final paint = AnimatedBuilder(
          animation: _drop,
          builder: (context, _) => CustomPaint(
            size: size,
            painter: painter.copyWith(drop: _drop.value),
          ),
        );
        if (!widget.interactive) return paint;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: (d) => _onTap(d.localPosition, g, layout),
          child: paint,
        );
      },
    );
  }
}

class _ForestPainter extends CustomPainter {
  _ForestPainter({
    required this.data,
    required this.layout,
    required this.geometry,
    required this.time,
    required this.animate,
    required this.showCreatures,
    required this.night,
    required this.boost,
    required this.drop,
    required this.dropTreeId,
    required this.onHits,
  });

  final ForestData data;
  final ForestLayout layout;
  final IsoGeometry geometry;
  final double time;
  final bool animate;
  final bool showCreatures;
  final bool night;
  final Map<String, double> boost;
  final double drop;
  final String? dropTreeId;
  final ValueChanged<List<_CreatureHit>> onHits;

  _ForestPainter copyWith({double? drop}) => _ForestPainter(
    data: data,
    layout: layout,
    geometry: geometry,
    time: time,
    animate: animate,
    showCreatures: showCreatures,
    night: night,
    boost: boost,
    drop: drop ?? this.drop,
    dropTreeId: dropTreeId,
    onHits: onHits,
  );

  IsoGeometry get g => geometry;

  @override
  void paint(Canvas canvas, Size size) {
    final creatures = creaturesFor(data.liveTrees);
    if (showCreatures) _paintSky(canvas, size);
    _paintLand(canvas);
    if (layout.pondTiles.isNotEmpty) _paintPond(canvas);
    _paintItems(canvas);
    if (showCreatures && animate) _paintWind(canvas, size);
    if (night) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()..color = ForestPalette.night.withValues(alpha: 0.15),
      );
    }
    final hits = <_CreatureHit>[];
    if (showCreatures) {
      _paintCreatures(canvas, creatures, hits);
    }
    onHits(hits);
  }

  // Gökyüzü: güneş (gündüz) ve bulutlar.
  void _paintSky(Canvas canvas, Size size) {
    if (!night) {
      final c = Offset(size.width - 36, 34);
      canvas.drawCircle(
        c,
        20,
        Paint()..color = ForestPalette.sun.withValues(alpha: 0.3),
      );
      canvas.drawCircle(c, 13, Paint()..color = ForestPalette.sun);
    }
    void cloud(double x, double y, double s, double period, double phase) {
      final v = animate
          ? Curves.easeInOut.transform(_pingPong(time + phase, period))
          : 0.0;
      final o = Offset(x + 90 * v, y);
      final p = Paint()..color = ForestPalette.cloud.withValues(alpha: 0.88);
      canvas.drawOval(
        Rect.fromCenter(center: o, width: 46 * s, height: 16 * s),
        p,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: o + Offset(-8 * s, -6 * s),
          width: 24 * s,
          height: 16 * s,
        ),
        p,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: o + Offset(8 * s, -8 * s),
          width: 22 * s,
          height: 18 * s,
        ),
        p,
      );
    }

    cloud(size.width * 0.12, 30, 1, 40, 0);
    cloud(size.width * 0.5, 54, 0.75, 55, 20);
  }

  void _paintLand(Canvas canvas) {
    final n = layout.n.toDouble();
    final t = Offset(0, g.thickness);
    final a = g.corner(0, 0), b = g.corner(n, 0);
    final c = g.corner(n, n), d = g.corner(0, n);

    Path poly(List<Offset> pts) => Path()..addPolygon(pts, true);
    canvas.drawPath(
      poly([d, c, c + t, d + t]),
      Paint()..color = ForestPalette.landLeft,
    );
    canvas.drawPath(
      poly([c, b, b + t, c + t]),
      Paint()..color = ForestPalette.landRight,
    );
    // Yan yüzde %35–50 yükseklikte toprak şeridi.
    final s1 = Offset(0, g.thickness * 0.35), s2 = Offset(0, g.thickness * 0.5);
    final soil = Paint()..color = ForestPalette.soil.withValues(alpha: 0.35);
    canvas.drawPath(poly([d + s1, c + s1, c + s2, d + s2]), soil);
    canvas.drawPath(poly([c + s1, b + s1, b + s2, c + s2]), soil);
    canvas.drawPath(poly([a, b, c, d]), Paint()..color = ForestPalette.landTop);

    final line = Paint()
      ..color = ForestPalette.grid
      ..strokeWidth = 1;
    for (var k = 1; k < layout.n; k++) {
      canvas.drawLine(
        g.corner(k.toDouble(), 0),
        g.corner(k.toDouble(), n),
        line,
      );
      canvas.drawLine(
        g.corner(0, k.toDouble()),
        g.corner(n, k.toDouble()),
        line,
      );
    }
  }

  void _paintPond(Canvas canvas) {
    final tiles = layout.pondTiles;
    final a = tiles.first;
    final c = g.corner(a.i + 1, a.j + 1);
    final w = g.hw * 3.2, h = g.hh * 3.2;
    canvas.drawOval(
      Rect.fromCenter(center: c, width: w, height: h),
      Paint()..color = ForestPalette.pondOuter,
    );
    canvas.drawOval(
      Rect.fromCenter(center: c, width: w * 0.8, height: h * 0.76),
      Paint()..color = ForestPalette.pondInner,
    );
    for (var k = 0; k < 2; k++) {
      final p = animate ? (time / 2.6 + k * 0.5) % 1 : 0.25;
      final o =
          0.2 + 0.7 * Curves.easeInOut.transform(p < 0.5 ? p * 2 : (1 - p) * 2);
      final y = c.dy - h * 0.12 + k * h * 0.2;
      final x = c.dx - w * 0.18 + k * w * 0.14;
      canvas.drawLine(
        Offset(x, y),
        Offset(x + w * 0.16, y),
        Paint()
          ..color = ForestPalette.cloud.withValues(alpha: o)
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  // Ağaçlar, çiçekler ve otlar: karo merkezinin y değerine göre (arkadan öne).
  void _paintItems(Canvas canvas) {
    final items = <(double, void Function())>[];
    final flowerScale = math.min(1.0, g.hw / 30) * 0.9;
    final flower = artFlower.children[0];
    final grass = artFlower.children[1];

    for (var k = 0; k < layout.flowerTiles.length; k++) {
      final c = g.center(layout.flowerTiles[k]);
      final color = ForestPalette.flowers[k % ForestPalette.flowers.length];
      items.add((
        c.dy,
        () {
          canvas.save();
          canvas.translate(c.dx - 4 * flowerScale, c.dy);
          canvas.scale(flowerScale);
          paintArt(
            canvas,
            flower,
            ArtStyle(
              time: time,
              delayOffset: k * 0.6,
              animate: animate,
              recolor: (x) => x == ForestPalette.flowers.first ? color : x,
            ),
          );
          canvas.translate(-6, 0);
          paintArt(canvas, grass, ArtStyle(time: time, animate: animate));
          canvas.restore();
        },
      ));
    }
    for (var k = 0; k < layout.grassTiles.length; k++) {
      final c = g.center(layout.grassTiles[k]);
      items.add((
        c.dy,
        () {
          canvas.save();
          canvas.translate(c.dx - 14 * flowerScale, c.dy);
          canvas.scale(flowerScale);
          paintArt(
            canvas,
            grass,
            ArtStyle(time: time, delayOffset: k * 0.9, animate: animate),
          );
          canvas.restore();
        },
      ));
    }
    for (var k = 0; k < data.trees.length; k++) {
      final tree = data.trees[k];
      final c = g.center(layout.treeTiles[k]);
      items.add((c.dy, () => _paintTree(canvas, tree, c, k)));
    }
    items.sort((a, b) => a.$1.compareTo(b.$1));
    for (final i in items) {
      i.$2();
    }
  }

  void _paintTree(Canvas canvas, ForestTree tree, Offset c, int index) {
    final species = tree.session.speciesId;
    canvas.save();
    canvas.translate(c.dx, c.dy);
    var s = g.treeScale;
    if (tree.session.id == dropTreeId && drop < 1) {
      final e = const ElasticOutCurve(0.9).transform(drop);
      canvas.translate(
        0,
        -40 * (1 - Curves.easeIn.transform(math.min(1, drop * 2))),
      );
      s *= 0.9 + 0.1 * e;
    }
    canvas.scale(s);
    if (tree.withered) {
      canvas.rotate(8 * math.pi / 180);
      paintArt(
        canvas,
        matureArt(species),
        ArtStyle(recolor: witherRecolor(species), animate: false),
      );
    } else {
      if (animate) {
        // Rüzgâr soldan sağa dalga gibi geçer.
        final delay = (c.dx - g.left) / g.width * 0.9;
        canvas.rotate(gustDegrees(time - delay) * math.pi / 180);
      }
      paintArt(
        canvas,
        matureArt(species),
        ArtStyle(time: time, delayOffset: index * 0.7, animate: animate),
      );
    }
    canvas.restore();
  }

  // Esinti anında (döngünün %56–86'sı) 2–3 beyaz rüzgâr çizgisi.
  void _paintWind(Canvas canvas, Size size) {
    for (var k = 0; k < 3; k++) {
      final p = ((time - k * 0.25) / 7) % 1;
      if (p < 0.56 || p > 0.86) continue;
      final y = g.origin.dy + g.n * g.hh * (0.3 + 0.3 * k) - 60 * g.treeScale;
      final path = Path()..moveTo(-20, y);
      for (var x = 0.0; x <= size.width + 40; x += 20) {
        path.lineTo(x, y + math.sin(x / 38 + k) * 5);
      }
      final metric = path.computeMetrics().first;
      final f = (p - 0.56) / 0.30;
      final start = f * (metric.length + 60) - 60;
      final opacity = p < 0.60
          ? (p - 0.56) / 0.04 * 0.9
          : p > 0.80
          ? (0.86 - p) / 0.06 * 0.9
          : 0.9;
      canvas.drawPath(
        metric.extractPath(math.max(0, start), start + 60),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.round
          ..color = ForestPalette.wind.withValues(alpha: opacity.clamp(0, 1)),
      );
    }
  }

  void _paintCreatures(
    Canvas canvas,
    Set<Creature> creatures,
    List<_CreatureHit> hits,
  ) {
    final live = [
      for (var k = 0; k < data.trees.length; k++)
        if (!data.trees[k].withered) g.center(layout.treeTiles[k]),
    ];
    if (live.isEmpty) return;
    final creatureScale = math.max(0.45, g.hw / 30);

    if (night) {
      if (creatures.contains(Creature.orangeButterfly)) {
        _paintFireflies(canvas, live.length >= 20 ? 3 : 2);
      }
    } else {
      if (creatures.contains(Creature.orangeButterfly)) {
        _paintButterfly(canvas, hits, 'b1', live, 16, false, creatureScale);
      }
      if (creatures.contains(Creature.blueButterfly)) {
        _paintButterfly(canvas, hits, 'b2', live, 19, true, creatureScale);
      }
      final flowers = layout.flowerTiles.map(g.center).toList();
      final beeStops = flowers.length >= 3 ? flowers : live;
      if (creatures.contains(Creature.bee)) {
        _paintBee(canvas, hits, 'e1', beeStops, 10, creatureScale);
      }
      if (creatures.contains(Creature.secondBee)) {
        _paintBee(
          canvas,
          hits,
          'e2',
          beeStops.reversed.toList(),
          12,
          creatureScale,
        );
      }
    }
    if (creatures.contains(Creature.birds)) {
      _paintBird(canvas, live, 0, creatureScale);
      _paintBird(canvas, live, 6, creatureScale);
    }
  }

  /// Ağaçların arasından geçen kapalı rota (4–5 nokta).
  Path _route(List<Offset> stops, double lift, int seed) {
    final count = math.min(5, math.max(stops.length, 1));
    final pts = <Offset>[
      for (var k = 0; k < count; k++)
        stops[(k * stops.length ~/ count + seed) % stops.length] +
            Offset(((k * 37 + seed * 11) % 21 - 10) * g.hw / 15, lift),
    ];
    if (pts.length < 3) {
      final c = pts.first;
      pts
        ..clear()
        ..addAll([
          c + Offset(-g.hw, lift * 0.2),
          c + Offset(0, -g.hw * 0.6),
          c + Offset(g.hw, lift * 0.2),
        ]);
    }
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var k = 0; k < pts.length; k++) {
      final p0 = pts[(k - 1 + pts.length) % pts.length];
      final p1 = pts[k];
      final p2 = pts[(k + 1) % pts.length];
      final p3 = pts[(k + 2) % pts.length];
      final c1 = p1 + (p2 - p0) / 6;
      final c2 = p2 - (p3 - p1) / 6;
      path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p2.dx, p2.dy);
    }
    return path;
  }

  Offset _along(Path path, double u) {
    final m = path.computeMetrics().first;
    return m.getTangentForOffset(m.length * (u % 1))!.position;
  }

  void _paintButterfly(
    Canvas canvas,
    List<_CreatureHit> hits,
    String key,
    List<Offset> live,
    double period,
    bool blue,
    double s,
  ) {
    final extra = boost[key] ?? 0;
    final route = _route(live, -70 * g.treeScale, blue ? 3 : 0);
    final pos = _along(route, animate ? (time + extra) / period : 0);
    hits.add(_CreatureHit(key, pos));
    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.scale(s * 0.95);
    paintArt(
      canvas,
      artButterfly,
      ArtStyle(
        time: time + extra * 2,
        animate: animate,
        recolor: blue
            ? (c) => c == ForestPalette.butterflyOrange
                  ? ForestPalette.butterflyBlue
                  : c == ForestPalette.butterflyOrangeLight
                  ? ForestPalette.butterflyBlueLight
                  : c
            : null,
      ),
    );
    canvas.restore();
  }

  void _paintBee(
    Canvas canvas,
    List<_CreatureHit> hits,
    String key,
    List<Offset> stops,
    double period,
    double s,
  ) {
    final route = _route(stops, -14 * s, key.length);
    var pos = _along(route, animate ? time / period : 0.3);
    // Dokununca etrafında bir tur atar.
    final spin = boost[key] ?? 0;
    if (spin > 0) {
      final a = spin / 1.2 * 2 * math.pi;
      pos += Offset(math.cos(a) * 12 - 12, math.sin(a) * 12);
    }
    hits.add(_CreatureHit(key, pos));
    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.scale(s * 0.95);
    paintArt(canvas, artBee, ArtStyle(time: time, animate: animate));
    canvas.restore();
  }

  /// Kuş: girer, bir ağacın tepesine konar (%22–26), 2 kez zıplar
  /// (%40–48), uçup gider (%64–90). 12 sn döngü.
  void _paintBird(Canvas canvas, List<Offset> live, double offset, double s) {
    final t = animate ? time + offset : offset;
    final cycle = (t / 12).floor();
    final u = (t / 12) % 1;
    if (animate && u > 0.9) return;
    final target =
        live[(cycle * 7 + offset.toInt()) % live.length] +
        Offset(0, -122 * g.treeScale);
    final start = Offset(-20, target.dy - 60);
    final end = Offset(g.origin.dx + g.n * g.hw + 40, target.dy - 80);
    Offset pos;
    var flying = true;
    if (!animate) {
      pos = target;
      flying = false;
    } else if (u < 0.22) {
      pos = Offset.lerp(start, target, Curves.easeInOut.transform(u / 0.22))!;
    } else if (u < 0.64) {
      flying = false;
      pos = target;
      if (u >= 0.40 && u < 0.48) {
        final h = ((u - 0.40) / 0.04) % 1;
        pos += Offset(0, -math.sin(h * math.pi) * 4);
      }
    } else {
      pos = Offset.lerp(
        target,
        end,
        Curves.easeInOut.transform((u - 0.64) / 0.26),
      )!;
    }
    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.scale(s * 1.05);
    paintArt(canvas, artBird, ArtStyle(time: time, animate: flying));
    canvas.restore();
  }

  void _paintFireflies(Canvas canvas, int count) {
    final c = g.corner(g.n / 2, g.n / 2);
    for (var k = 0; k < count; k++) {
      final t = animate ? time : k * 2.0;
      final pos =
          c +
          Offset(
            math.sin(t * 0.37 + k * 2.1) * g.hw * g.n * 0.55,
            math.cos(t * 0.29 + k * 1.3) * g.hh * g.n * 0.5 - g.hw,
          );
      final blink = 0.35 + 0.65 * (0.5 + 0.5 * math.sin(t * 2.2 + k * 1.7));
      canvas.drawCircle(
        pos,
        5,
        Paint()
          ..color = ForestPalette.firefly.withValues(alpha: 0.35 * blink)
          ..maskFilter = const ui.MaskFilter.blur(BlurStyle.normal, 4),
      );
      canvas.drawCircle(
        pos,
        1.8,
        Paint()..color = ForestPalette.firefly.withValues(alpha: blink),
      );
    }
  }

  @override
  bool shouldRepaint(_ForestPainter old) =>
      old.time != time ||
      old.data != data ||
      old.drop != drop ||
      old.night != night ||
      old.animate != animate ||
      old.geometry.hw != geometry.hw;
}

double _pingPong(double t, double period) {
  final p = (t / period) % 2;
  return p <= 1 ? p : 2 - p;
}

/// Paylaşım görseli için ormanın hareketsiz çizimi (canlılar yerinde).
void paintForestStill(
  Canvas canvas,
  Size size, {
  required ForestData data,
  required int baseGrid,
  required bool night,
}) {
  final layout = ForestLayout.compute(
    trees: data.trees.length,
    liveTrees: data.liveTrees,
    baseGrid: baseGrid,
  );
  // Telefondaki ölçülerle çiz, sonra alana büyüt.
  final k = size.width / 350;
  final phone = Size(350, size.height / k);
  canvas.save();
  canvas.scale(k);
  _ForestPainter(
    data: data,
    layout: layout,
    geometry: IsoGeometry.fit(phone, n: layout.n, baseGrid: baseGrid),
    time: 0,
    animate: false,
    showCreatures: true,
    night: night,
    boost: const {},
    drop: 1,
    dropTreeId: null,
    onHits: (_) {},
  ).paint(canvas, phone);
  canvas.restore();
}
