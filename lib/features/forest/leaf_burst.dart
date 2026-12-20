import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/motion.dart';

/// Seans bitince taçtan 10–12 yaprak ve 5 altın coin dairesel olarak
/// dışarı fırlar (36–52 px), sonra 70 px düşerek kaybolur. 1,5 sn, tek sefer.
class LeafBurst extends StatefulWidget {
  const LeafBurst({
    super.key,
    required this.leafColor,
    required this.coinColor,
    required this.child,
    this.origin = const Alignment(0, -0.25),
  });

  final Color leafColor;
  final Color coinColor;
  final Widget child;
  final Alignment origin;

  @override
  State<LeafBurst> createState() => _LeafBurstState();
}

class _LeafBurstState extends State<LeafBurst>
    with SingleTickerProviderStateMixin {
  late final _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );
  late final List<_Particle> _particles;

  @override
  void initState() {
    super.initState();
    final rnd = math.Random(7);
    final leaves = 10 + rnd.nextInt(3);
    _particles = [
      for (var i = 0; i < leaves + 5; i++)
        _Particle(
          angle: (i / (leaves + 5)) * 2 * math.pi + rnd.nextDouble() * 0.4,
          distance: 36 + rnd.nextDouble() * 16,
          coin: i >= leaves,
          spin: rnd.nextDouble() * 2 - 1,
        ),
    ];
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!context.reduceMotion && !_ctrl.isAnimating && _ctrl.value == 0) {
      _ctrl.forward();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _ctrl,
              builder: (context, _) => CustomPaint(
                painter: _BurstPainter(
                  t: _ctrl.value,
                  particles: _particles,
                  origin: widget.origin,
                  leaf: widget.leafColor,
                  coin: widget.coinColor,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Particle {
  const _Particle({
    required this.angle,
    required this.distance,
    required this.coin,
    required this.spin,
  });
  final double angle;
  final double distance;
  final bool coin;
  final double spin;
}

class _BurstPainter extends CustomPainter {
  _BurstPainter({
    required this.t,
    required this.particles,
    required this.origin,
    required this.leaf,
    required this.coin,
  });

  final double t;
  final List<_Particle> particles;
  final Alignment origin;
  final Color leaf;
  final Color coin;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    final o = origin.alongSize(size);
    // %0–40 dışarı fırlama, %40–100 düşüş ve solma.
    final out = Curves.easeOut.transform((t / 0.4).clamp(0, 1));
    final fall = ((t - 0.4) / 0.6).clamp(0.0, 1.0);
    final alpha = t < 0.15 ? t / 0.15 : 1 - fall;
    for (final p in particles) {
      final r = p.distance * (out + 0.25 * fall);
      final pos =
          o +
          Offset(
            math.cos(p.angle) * r,
            math.sin(p.angle) * r + 70 * fall * fall,
          );
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(p.spin * 320 * t * math.pi / 180);
      final paint = Paint()
        ..color = (p.coin ? coin : leaf).withValues(alpha: alpha);
      if (p.coin) {
        canvas.drawCircle(Offset.zero, 5, paint);
      } else {
        canvas.drawPath(
          Path()
            ..moveTo(0, 0)
            ..cubicTo(3, -3, 7, -2, 7, 0)
            ..cubicTo(5, 3, 2, 3, 0, 0),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_BurstPainter old) => old.t != t;
}

/// "pop": 0,6 → 1,12 → 1, 0,4 sn.
class Pop extends StatelessWidget {
  const Pop({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (context.reduceMotion) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 400),
      builder: (context, t, child) {
        final s = t < 0.6
            ? 0.6 + (1.12 - 0.6) * Curves.easeOut.transform(t / 0.6)
            : 1.12 - 0.12 * Curves.easeOut.transform((t - 0.6) / 0.4);
        return Transform.scale(scale: s, child: child);
      },
      child: child,
    );
  }
}
