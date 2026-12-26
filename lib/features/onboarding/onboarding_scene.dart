import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/motion.dart';
import '../../core/theme/app_theme.dart';
import '../farm/farm_card.dart';
import '../farm/farm_model.dart';
import '../farm/farm_samples.dart';

/// Tanıtım sayfasının sahnesi: kart içinde canlı örnek çiftlik.
/// - [page] 0: ekinler tohumdan hasada büyür, sonra baştan başlar.
/// - [page] 1: çiftlik solar ve durur; uygulamadan çıkılmıştır.
/// - [page] 2: binaları, hayvanları ve ağaçlarıyla büyümüş çiftlik.
class OnboardingScene extends ConsumerStatefulWidget {
  const OnboardingScene({super.key, required this.page, this.active = true});

  /// Tasarımdaki kartın oranı (EK D 1).
  static const aspectRatio = 350 / 330;

  final int page;

  /// Ekranda görünen sayfa: hareket her girişte baştan oynar.
  final bool active;

  @override
  ConsumerState<OnboardingScene> createState() => _OnboardingSceneState();
}

class _OnboardingSceneState extends ConsumerState<OnboardingScene>
    with SingleTickerProviderStateMixin {
  /// Büyümenin bölündüğü adım; her adımda harita bir kez yenilenir.
  static const _steps = 16;

  late final _motion = AnimationController(
    vsync: this,
    duration: widget.page == 0
        ? const Duration(seconds: 7)
        : const Duration(milliseconds: 1600),
  );
  late final FarmState _farm = sampleFarm(
    widget.page == 2 ? FarmSample.full : FarmSample.middle,
  );
  var _playing = false;

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  void _sync(bool play) {
    if (play == _playing) return;
    _playing = play;
    if (!play) {
      _motion.stop();
    } else if (widget.page == 0) {
      _motion.repeat();
    } else if (widget.page == 1) {
      _motion.forward(from: 0);
    }
  }

  /// Bütün ekinler [growth] kadar büyümüş çiftlik (0–1).
  FarmState _grown(double growth) => _farm.copyWith(
    items: [
      for (final i in _farm.items)
        i.crop == null ? i : i.grown((i.produce!.seconds * growth).round()),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final still = context.reduceMotion || !ref.watch(motionAllowedProvider);
    _sync(widget.active && !still);
    return AspectRatio(
      aspectRatio: OnboardingScene.aspectRatio,
      child: switch (widget.page) {
        0 => _Growing(
          motion: _motion,
          steps: _steps,
          still: still,
          farmAt: _grown,
        ),
        1 => _Paused(motion: _motion, still: still, farm: _farm),
        _ => TickerMode(
          enabled: widget.active,
          child: FarmCard(farm: _farm),
        ),
      },
    );
  }
}

class _Growing extends StatefulWidget {
  const _Growing({
    required this.motion,
    required this.steps,
    required this.still,
    required this.farmAt,
  });

  final Animation<double> motion;
  final int steps;
  final bool still;
  final FarmState Function(double growth) farmAt;

  @override
  State<_Growing> createState() => _GrowingState();
}

class _GrowingState extends State<_Growing> {
  late var _step = _now;
  late var _farm = widget.farmAt(_step / widget.steps);

  /// Döngünün ilk yarısı büyüme, ikinci yarısı "beni topla".
  int get _now => widget.still
      ? widget.steps
      : (widget.motion.value * 2 * widget.steps).floor().clamp(0, widget.steps);

  @override
  void initState() {
    super.initState();
    widget.motion.addListener(_tick);
  }

  @override
  void didUpdateWidget(_Growing old) {
    super.didUpdateWidget(old);
    _tick();
  }

  @override
  void dispose() {
    widget.motion.removeListener(_tick);
    super.dispose();
  }

  void _tick() {
    if (_now == _step) return;
    setState(() {
      _step = _now;
      _farm = widget.farmAt(_step / widget.steps);
    });
  }

  // Hasat vakti gelince balonlar ve "beni topla" hareketi görünür.
  @override
  Widget build(BuildContext context) =>
      FarmCard(farm: _farm, calm: _step < widget.steps);
}

class _Paused extends StatelessWidget {
  const _Paused({
    required this.motion,
    required this.still,
    required this.farm,
  });

  final Animation<double> motion;
  final bool still;
  final FarmState farm;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AnimatedBuilder(
      animation: motion,
      builder: (context, child) {
        // Önce kısa bir süre canlı görünür, sonra solar.
        final v = still
            ? 1.0
            : const Interval(
                0.5,
                1,
                curve: Curves.easeOut,
              ).transform(motion.value);
        return Stack(
          fit: StackFit.expand,
          children: [
            ColorFiltered(
              colorFilter: _fade(v),
              child: TickerMode(enabled: v == 0, child: child!),
            ),
            Center(
              child: Opacity(
                opacity: v,
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: c.surface,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.pause_rounded, size: 44, color: c.primary),
                ),
              ),
            ),
          ],
        );
      },
      child: FarmCard(farm: farm),
    );
  }

  /// Renkleri [v] kadar soldurur.
  static ColorFilter _fade(double v) {
    final k = 1 - 0.8 * v;
    final r = 0.213 * (1 - k), g = 0.715 * (1 - k), b = 0.072 * (1 - k);
    return ColorFilter.matrix([
      r + k, g, b, 0, 0, //
      r, g + k, b, 0, 0,
      r, g, b + k, 0, 0,
      0, 0, 0, 1, 0,
    ]);
  }
}
