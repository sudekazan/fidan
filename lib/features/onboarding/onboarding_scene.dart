import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/motion.dart';
import '../../core/theme/app_theme.dart';
import '../forest/art/art.dart';
import '../forest/art/art_data.g.dart';
import '../forest/art/forest_palette.dart';
import '../forest/art/tree_art.dart';
import '../forest/tree_view.dart';

/// Tanıtım sayfasının sahnesi (EK D 1): açık yeşil kart, çimen tümseği,
/// bulutlar, rüzgâr çizgileri.
/// - [page] 0: çam ve kiraz arasında büyüyüp yaprak saçan çınar, kelebek.
/// - [page] 1: ortadaki çınar kurur.
/// - [page] 2: çiçekleri ve canlılarıyla küçük bir orman.
class OnboardingScene extends ConsumerStatefulWidget {
  const OnboardingScene({super.key, required this.page, this.active = true});

  final int page;

  /// Ekranda görünen sayfa: kuruma her girişte baştan oynar.
  final bool active;

  @override
  ConsumerState<OnboardingScene> createState() => _OnboardingSceneState();
}

class _OnboardingSceneState extends ConsumerState<OnboardingScene>
    with TickerProviderStateMixin {
  late final Ticker _ticker;
  double _time = 0;
  Duration _last = Duration.zero;

  late final AnimationController _wither = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  );

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((elapsed) {
      final dt = (elapsed - _last).inMicroseconds / 1e6;
      _last = elapsed;
      setState(() => _time += dt);
    });
    _startWither();
  }

  @override
  void didUpdateWidget(OnboardingScene old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active) _startWither();
  }

  void _startWither() {
    if (widget.page != 1 || !widget.active) return;
    _wither.forward(from: 0);
  }

  @override
  void dispose() {
    _ticker.dispose();
    _wither.dispose();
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

  @override
  Widget build(BuildContext context) {
    final reduce = context.reduceMotion;
    final animate =
        !reduce && widget.active && ref.watch(motionAllowedProvider);
    _syncTicker(animate);
    if (reduce && _wither.isAnimating) _wither.value = 1;
    final c = context.colors;
    return AspectRatio(
      aspectRatio: OnboardingPainter.canvas.aspectRatio,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: RepaintBoundary(
          child: AnimatedBuilder(
            animation: _wither,
            builder: (context, _) => CustomPaint(
              painter: OnboardingPainter(
                page: widget.page,
                time: _time,
                animate: animate,
                wither: _wither.value,
                background: c.scene,
                leaf: c.primary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Sahnenin çizimi; tasarım tuvali 350×330, boyuta göre ölçeklenir.
class OnboardingPainter extends CustomPainter {
  OnboardingPainter({
    required this.page,
    required this.time,
    required this.animate,
    required this.wither,
    required this.background,
    required this.leaf,
  });

  static const canvas = Size(350, 330);

  final int page;
  final double time;
  final bool animate;
  final double wither;
  final Color background;
  final Color leaf;

  /// 7 sn'lik döngüdeki konum (esinti, büyüme ve yaprak saçma ortak).
  double get _cycle => animate ? (time / 7) % 1 : 1;

  @override
  void paint(Canvas c, Size size) {
    c.drawRect(Offset.zero & size, Paint()..color = background);
    c.save();
    c.scale(size.width / canvas.width);
    _paintClouds(c);
    _paintMound(c);
    switch (page) {
      case 0:
        _tree(c, 'cam', 66, 276, 0.98, 0);
        _tree(c, 'kiraz', 286, 276, 0.98, 1.4);
        _growingPlane(c);
      case 1:
        _tree(c, 'cam', 66, 276, 0.98, 0);
        _tree(c, 'kiraz', 286, 276, 0.98, 1.4);
        _witheringPlane(c);
      default:
        _forest(c);
    }
    _paintWind(c);
    if (page == 0) {
      _butterfly(c, const Offset(262, 92), 30, 9, 0, false);
    }
    c.restore();
  }

  void _paintClouds(Canvas c) {
    void cloud(double x, double y, double s, double period, double phase) {
      final v = animate
          ? Curves.easeInOut.transform(_pingPong(time + phase, period))
          : 0.0;
      final o = Offset(x + 60 * v, y);
      final p = Paint()..color = ForestPalette.cloud.withValues(alpha: 0.9);
      c.drawOval(Rect.fromCenter(center: o, width: 46 * s, height: 16 * s), p);
      c.drawOval(
        Rect.fromCenter(
          center: o + Offset(-8 * s, -6 * s),
          width: 24 * s,
          height: 16 * s,
        ),
        p,
      );
      c.drawOval(
        Rect.fromCenter(
          center: o + Offset(8 * s, -8 * s),
          width: 22 * s,
          height: 18 * s,
        ),
        p,
      );
    }

    cloud(48, 52, 1.1, 30, 0);
    cloud(212, 36, 0.8, 38, 12);
  }

  // Çimen tümseği: önde koyu, üstte açık yeşil.
  void _paintMound(Canvas c) {
    final back = Path()
      ..moveTo(-10, 340)
      ..lineTo(-10, 282)
      ..cubicTo(80, 246, 270, 246, 360, 282)
      ..lineTo(360, 340)
      ..close();
    c.drawPath(back, Paint()..color = ForestPalette.landTop);
    final front = Path()
      ..moveTo(-10, 340)
      ..lineTo(-10, 300)
      ..cubicTo(90, 278, 260, 278, 360, 300)
      ..lineTo(360, 340)
      ..close();
    c.drawPath(front, Paint()..color = ForestPalette.landLeft);
  }

  void _tree(
    Canvas c,
    String species,
    double x,
    double y,
    double s,
    double delay,
  ) {
    c.save();
    c.translate(x, y);
    c.scale(s);
    if (animate) c.rotate(gustDegrees(time - x / 350 * 0.9) * math.pi / 180);
    paintArt(
      c,
      matureArt(species),
      ArtStyle(time: time, delayOffset: delay, animate: animate),
    );
    c.restore();
  }

  // EK B growloop: 7 sn döngünün %8–18'inde 0,55 → 1,08 → 1; %13'ten
  // itibaren taçtan yapraklar saçılır.
  void _growingPlane(Canvas c) {
    final p = _cycle;
    final grow = p < 0.08 ? 0.0 : math.min(1.0, (p - 0.08) / 0.10);
    c.save();
    c.translate(175, 270);
    c.scale(1.4);
    c.scale(growthScale(grow));
    if (animate) c.rotate(gustDegrees(time - 0.45) * math.pi / 180);
    paintArt(
      c,
      matureArt('cinar'),
      ArtStyle(time: time, delayOffset: 0.7, animate: animate),
    );
    c.restore();
    if (animate) _burst(c, const Offset(175, 140), p);
  }

  void _burst(Canvas c, Offset o, double p) {
    if (p < 0.13 || p > 0.70) return;
    for (var k = 0; k < 11; k++) {
      final a = -math.pi / 2 + (k - 5) / 5 * math.pi * 0.95;
      final r = 70.0 + (k % 3) * 12;
      final d = Offset(math.cos(a), math.sin(a)) * r;
      double opacity;
      Offset pos;
      double rot;
      if (p < 0.42) {
        final t = Curves.easeOut.transform((p - 0.13) / 0.29);
        pos = o + d * t;
        rot = 160 * t;
        opacity = math.min(1, (p - 0.13) / 0.02);
      } else {
        final t = Curves.easeOut.transform((p - 0.42) / 0.28);
        pos = o + d * (1 + 0.25 * t) + Offset(0, 70 * t);
        rot = 160 + 160 * t;
        opacity = 1 - t;
      }
      c.save();
      c.translate(pos.dx, pos.dy);
      c.rotate(rot * math.pi / 180);
      c.drawOval(
        Rect.fromCenter(center: Offset.zero, width: 13, height: 7),
        Paint()
          ..color = leaf.withValues(alpha: opacity * (0.7 + 0.1 * (k % 4))),
      );
      c.restore();
    }
  }

  void _witheringPlane(Canvas c) {
    final w = Curves.easeOut.transform(wither);
    final dry = witherRecolor('cinar');
    c.save();
    c.translate(175, 270);
    c.scale(1.4);
    c.rotate(8 * w * math.pi / 180);
    paintArt(
      c,
      matureArt('cinar'),
      ArtStyle(
        time: time,
        // Kurumuş ağaç sallanmaz.
        animate: animate && w == 0,
        recolor: w == 0 ? null : (x) => Color.lerp(x, dry(x), w)!,
      ),
    );
    c.restore();
  }

  void _forest(Canvas c) {
    // Arka sıra küçük, ön sıra büyük: arkadan öne.
    _tree(c, 'ihlamur', 108, 262, 0.72, 0.3);
    _tree(c, 'sedir', 244, 262, 0.72, 1.1);
    _flowers(c, const [Offset(150, 268), Offset(205, 266)], 0);
    _tree(c, 'cam', 46, 292, 0.84, 0);
    _tree(c, 'zeytin', 304, 292, 0.84, 2.1);
    _tree(c, 'cinar', 175, 290, 1.02, 0.7);
    _flowers(c, const [
      Offset(96, 304),
      Offset(124, 312),
      Offset(232, 310),
      Offset(262, 302),
    ], 2);
    _butterfly(c, const Offset(96, 96), 26, 11, 0, false);
    _butterfly(c, const Offset(262, 112), 22, 13, 4, true);
    _bee(c, const Offset(232, 238), 9);
    _bird(c);
  }

  void _flowers(Canvas c, List<Offset> at, int colorStart) {
    final flower = artFlower.children[0];
    final grass = artFlower.children[1];
    for (var k = 0; k < at.length; k++) {
      final color = ForestPalette
          .flowers[(colorStart + k) % ForestPalette.flowers.length];
      c.save();
      c.translate(at[k].dx, at[k].dy);
      c.scale(0.9);
      paintArt(
        c,
        flower,
        ArtStyle(
          time: time,
          delayOffset: k * 0.6,
          animate: animate,
          recolor: (x) => x == ForestPalette.flowers.first ? color : x,
        ),
      );
      c.translate(-6, 0);
      paintArt(c, grass, ArtStyle(time: time, animate: animate));
      c.restore();
    }
  }

  // Kelebek bir merkez etrafında sekiz çizerek uçar.
  void _butterfly(
    Canvas c,
    Offset center,
    double r,
    double period,
    double phase,
    bool blue,
  ) {
    final a = animate ? (time + phase) / period * 2 * math.pi : 0.6;
    final pos = center + Offset(math.sin(a) * r * 1.6, math.sin(2 * a) * r / 2);
    c.save();
    c.translate(pos.dx, pos.dy);
    c.scale(0.85);
    paintArt(
      c,
      artButterfly,
      ArtStyle(
        time: time,
        animate: animate,
        recolor: blue
            ? (x) => x == ForestPalette.butterflyOrange
                  ? ForestPalette.butterflyBlue
                  : x == ForestPalette.butterflyOrangeLight
                  ? ForestPalette.butterflyBlueLight
                  : x
            : null,
      ),
    );
    c.restore();
  }

  void _bee(Canvas c, Offset center, double period) {
    final a = animate ? time / period * 2 * math.pi : 1.0;
    final pos = center + Offset(math.cos(a) * 34, math.sin(a * 2) * 10);
    c.save();
    c.translate(pos.dx, pos.dy);
    c.scale(0.8);
    paintArt(c, artBee, ArtStyle(time: time, animate: animate));
    c.restore();
  }

  // Kuş ortadaki ağacın tepesine konmuş, ara ara zıplar.
  void _bird(Canvas c) {
    final p = animate ? (time / 6) % 1 : 0.0;
    final hop = p > 0.4 && p < 0.48
        ? math.sin((p - 0.4) / 0.08 * 2 * math.pi).abs() * 4
        : 0.0;
    c.save();
    c.translate(190, 174 - hop);
    c.scale(0.85);
    paintArt(c, artBird, ArtStyle(time: time, animate: false));
    c.restore();
  }

  // Esinti anında (döngünün %56–86'sı) iki beyaz rüzgâr çizgisi.
  void _paintWind(Canvas c) {
    if (!animate) return;
    for (var k = 0; k < 2; k++) {
      final p = ((time - k * 0.25) / 7) % 1;
      if (p < 0.56 || p > 0.86) continue;
      final y = 110.0 + 46 * k;
      final path = Path()..moveTo(-20, y);
      for (var x = 0.0; x <= canvas.width + 40; x += 20) {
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
      c.drawPath(
        metric.extractPath(math.max(0, start), start + 60),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.round
          ..color = ForestPalette.wind.withValues(alpha: opacity.clamp(0, 1)),
      );
    }
  }

  static double _pingPong(double t, double period) {
    final p = (t / period) % 2;
    return p <= 1 ? p : 2 - p;
  }

  @override
  bool shouldRepaint(OnboardingPainter old) =>
      old.time != time ||
      old.wither != wither ||
      old.page != page ||
      old.animate != animate ||
      old.background != background ||
      old.leaf != leaf;
}
