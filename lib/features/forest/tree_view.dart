import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/motion.dart';
import '../timer/focus_timer.dart';
import 'art/art.dart';
import 'art/tree_art.dart';

/// Canlı ağaç: katmanlı yapraklar, sürekli sallanma, 7 sn'de bir rüzgâr
/// esintisi, düşen yapraklar. Aşama değişince yay gibi büyür (600 ms);
/// [animateWither] ile 800 ms'de kurur.
class TreeView extends ConsumerStatefulWidget {
  const TreeView({
    super.key,
    required this.speciesId,
    required this.stage,
    this.withered = false,
    this.animateWither = false,
    this.size = 140,
  });

  final String speciesId;
  final TreeStage stage;
  final bool withered;
  final bool animateWither;
  final double size;

  @override
  ConsumerState<TreeView> createState() => _TreeViewState();
}

class _TreeViewState extends ConsumerState<TreeView>
    with TickerProviderStateMixin {
  late final Ticker _ticker;
  double _time = 0;
  Duration _last = Duration.zero;

  late final AnimationController _grow = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
    value: 1,
  );
  late final AnimationController _wither = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
    value: widget.withered && !widget.animateWither ? 1 : 0,
  );

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((elapsed) {
      final dt = (elapsed - _last).inMicroseconds / 1e6;
      _last = elapsed;
      setState(() => _time += dt);
    });
    if (widget.withered && widget.animateWither) {
      _wither.forward();
    }
  }

  @override
  void didUpdateWidget(TreeView old) {
    super.didUpdateWidget(old);
    if (old.stage != widget.stage) _grow.forward(from: 0);
    if (!old.withered && widget.withered) _wither.forward(from: 0);
  }

  @override
  void dispose() {
    _ticker.dispose();
    _grow.dispose();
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
        !reduce && ref.watch(motionAllowedProvider) && !widget.withered;
    _syncTicker(animate);
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: Listenable.merge([_grow, _wither]),
        builder: (context, _) => CustomPaint(
          size: Size.square(widget.size),
          painter: _TreePainter(
            art: stageArt(widget.speciesId, widget.stage),
            time: _time,
            animate: animate,
            gust: animate && widget.stage != TreeStage.seed,
            growth: _grow.value,
            reduceMotion: reduce,
            wither: _wither.value,
            recolor: witherRecolor(widget.speciesId),
          ),
        ),
      ),
    );
  }
}

/// Büyüme eğrisi (EK B growloop): 0,55 → 1,08 → 1.
double growthScale(double t) {
  const curve = Cubic(0.2, 0.8, 0.3, 1);
  if (t >= 1) return 1;
  if (t < 0.6) return 0.55 + (1.08 - 0.55) * curve.transform(t / 0.6);
  return 1.08 - 0.08 * curve.transform((t - 0.6) / 0.4);
}

class _TreePainter extends CustomPainter {
  _TreePainter({
    required this.art,
    required this.time,
    required this.animate,
    required this.gust,
    required this.growth,
    required this.reduceMotion,
    required this.wither,
    required this.recolor,
  });

  final ArtGroup art;
  final double time;
  final bool animate;
  final bool gust;
  final double growth;
  final bool reduceMotion;
  final double wither;
  final Color Function(Color) recolor;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.height / artViewBox.height;
    canvas.save();
    canvas.translate(size.width / 2, -artViewBox.top * scale);
    canvas.scale(scale);
    // Aşama geçişi: hareketi azaltta yalnızca solma.
    final opacity = reduceMotion ? growth : 1.0;
    if (!reduceMotion && growth < 1) {
      final s = growthScale(growth);
      canvas.scale(s);
    }
    final lean = 8 * Curves.easeOut.transform(wither);
    var deg = lean;
    if (gust) deg += gustDegrees(time);
    if (deg != 0) canvas.rotate(deg * math.pi / 180);
    paintArt(
      canvas,
      art,
      ArtStyle(
        time: time,
        animate: animate,
        opacity: opacity,
        recolor: wither == 0
            ? null
            : (c) =>
                  Color.lerp(c, recolor(c), Curves.easeOut.transform(wither))!,
      ),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_TreePainter old) =>
      old.time != time ||
      old.art != art ||
      old.growth != growth ||
      old.wither != wither ||
      old.animate != animate;
}
