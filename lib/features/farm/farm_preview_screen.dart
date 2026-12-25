import 'dart:ui' show FramePhase, FrameTiming;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../l10n/l10n.dart';
import 'farm_model.dart';
import 'farm_scene.dart';

/// Harita denemesi (çiftlik planı 6, 1. adım). Yalnızca geliştirme ve
/// profil derlemesinde Ayarlar'dan açılır; örnek çiftlikleri gösterir.
class FarmPreviewScreen extends StatefulWidget {
  const FarmPreviewScreen({super.key});

  @override
  State<FarmPreviewScreen> createState() => _FarmPreviewScreenState();
}

class _FarmPreviewScreenState extends State<FarmPreviewScreen> {
  var _sample = FarmSample.middle;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          FarmScene(
            farm: sampleFarm(_sample),
            night: Theme.of(context).brightness == Brightness.dark,
          ),
          SafeArea(
            minimum: const EdgeInsets.all(AppSpacing.l),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton.filled(
                      style: IconButton.styleFrom(
                        backgroundColor: c.surface,
                        foregroundColor: c.text,
                        minimumSize: const Size.square(AppSpacing.minTouch),
                      ),
                      tooltip: MaterialLocalizations.of(context)
                          .backButtonTooltip,
                      onPressed: () => Navigator.maybePop(context),
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                    const _FrameMeter(),
                  ],
                ),
                const Spacer(),
                SegmentedButton<FarmSample>(
                  style: SegmentedButton.styleFrom(
                    backgroundColor: c.surface,
                    foregroundColor: c.text,
                    selectedBackgroundColor: c.primary,
                    selectedForegroundColor: c.onPrimary,
                    side: BorderSide(color: c.line),
                    minimumSize: const Size(0, AppSpacing.minTouch),
                  ),
                  showSelectedIcon: false,
                  segments: [
                    for (final s in FarmSample.values)
                      ButtonSegment(
                        value: s,
                        label: Text(switch (s) {
                          FarmSample.start => l10n.farmPreviewStart,
                          FarmSample.middle => l10n.farmPreviewMiddle,
                          FarmSample.full => l10n.farmPreviewFull,
                        }),
                      ),
                  ],
                  selected: {_sample},
                  onSelectionChanged: (s) => setState(() => _sample = s.first),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Akıcılık göstergesi: son 1 saniyede çizilen kare ve en uzun kare süresi.
class _FrameMeter extends StatefulWidget {
  const _FrameMeter();

  @override
  State<_FrameMeter> createState() => _FrameMeterState();
}

class _FrameMeterState extends State<_FrameMeter> {
  final _frames = <FrameTiming>[];
  int _fps = 0;
  int _worst = 0;

  @override
  void initState() {
    super.initState();
    SchedulerBinding.instance.addTimingsCallback(_onTimings);
  }

  @override
  void dispose() {
    SchedulerBinding.instance.removeTimingsCallback(_onTimings);
    super.dispose();
  }

  void _onTimings(List<FrameTiming> timings) {
    _frames.addAll(timings);
    int at(FrameTiming f) => f.timestampInMicroseconds(FramePhase.rasterFinish);
    final span = at(_frames.last) - at(_frames.first);
    if (span < 1000000) return;
    // Arayüz ve çizim ayrı iş parçacığında; kareyi uzun olan belirler.
    final worst = _frames
        .map(
          (f) => f.buildDuration > f.rasterDuration
              ? f.buildDuration
              : f.rasterDuration,
        )
        .reduce((a, b) => a > b ? a : b);
    setState(() {
      _fps = ((_frames.length - 1) * 1000000 / span).round();
      _worst = (worst.inMicroseconds / 1000).round();
    });
    _frames.clear();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.m,
          vertical: AppSpacing.s,
        ),
        child: Text(
          context.l10n.farmPreviewFrames(_fps, _worst),
          style: AppTypography.small.copyWith(color: c.text),
        ),
      ),
    );
  }
}
