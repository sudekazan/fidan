import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format.dart';
import '../../../core/router.dart';
import '../../../core/settings/settings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/ring.dart';
import '../../../core/widgets/tick_builder.dart';
import '../../../data/repositories/farm_repository.dart';
import '../../../l10n/l10n.dart';
import '../../farm/art/farm_art.dart';
import '../../farm/farm_outlook.dart';
import '../../farm/farm_thing_view.dart';
import '../../farm/product_row.dart';
import '../focus_controller.dart';

/// Mola: renkler mola rengine döner; isteğe bağlı nefes egzersizi.
/// Molada uygulamadan çıkmak serbesttir.
class BreakView extends ConsumerStatefulWidget {
  const BreakView({super.key, required this.state});

  /// Bu ekranın gösterdiği durum. Geçişte kaybolan ekran son hâlini korur;
  /// sağlayıcıyı kendisi izlerse boşalmış seansla çizilirdi.
  final FocusState state;

  @override
  ConsumerState<BreakView> createState() => _BreakViewState();
}

class _BreakViewState extends ConsumerState<BreakView> {
  /// Ekran açıldığında mola zaten bitmişse otomatik başlatma yapılmaz
  /// (kullanıcı uygulamada değilken odak başlamasın).
  bool? _wasFinishedOnOpen;
  bool _autoStarted = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final state = widget.state;
    final ctrl = ref.read(focusControllerProvider.notifier);
    final settings = ref.watch(settingsProvider);
    final timer = state.timer!;

    return ColoredBox(
      color: c.breakBackground,
      child: TickBuilder(
        builder: (context, now) {
          final finished = timer.isFinished(now);
          _wasFinishedOnOpen ??= finished;
          if (finished &&
              !_wasFinishedOnOpen! &&
              settings.autoStartFocus &&
              !_autoStarted) {
            _autoStarted = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              // Mola bu arada elle bitirildiyse odak başlamasın.
              if (!mounted) return;
              final phase = ref.read(focusControllerProvider).phase;
              if (phase == FocusPhase.onBreak) ctrl.start();
            });
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) => SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.screen,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: AppSpacing.l),
                          Text(
                            state.isLongBreak
                                ? l10n.breakLong
                                : l10n.breakShort,
                            textAlign: TextAlign.center,
                            style: AppTypography.small.copyWith(
                              color: c.breakColor,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            finished ? l10n.breakOver : l10n.breakTitle,
                            textAlign: TextAlign.center,
                            style: AppTypography.titleLarge,
                          ),
                          const SizedBox(height: AppSpacing.l),
                          Center(
                            child: SizedBox.square(
                              // Kısa ekranda halka küçülür, süre görünür kalır.
                              dimension: (constraints.maxHeight * 0.45).clamp(
                                150,
                                280,
                              ),
                              child: FittedBox(
                                child: TimerRing(
                                  progress: timer.progress(now) ?? 0,
                                  color: c.breakRing,
                                  trackColor: c.breakTrack,
                                  child: const _Breath(),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.m),
                          Semantics(
                            liveRegion: true,
                            label: l10n.minutesLeftA11y(
                              (timer.remaining(now)!.inSeconds / 60).ceil(),
                            ),
                            excludeSemantics: true,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                formatClock(timer.remaining(now)!),
                                style: AppTypography.timer,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.m),
                          if (ref.watch(farmProvider).value?.hasReady ??
                              false) ...[
                            FarmNudge(
                              text: l10n.breakHarvest,
                              icon: const FarmIcon(FarmArt.sickle),
                              onTap: () => context.go(AppRoutes.farm),
                            ),
                            const SizedBox(height: AppSpacing.m),
                          ],
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.l),
                              child: Text(
                                l10n.upNext(
                                  state.cyclePosition + 1,
                                  settings.longBreakEvery,
                                ),
                                textAlign: TextAlign.center,
                                style: AppTypography.body,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              // Düğme sabit: büyük yazıda da her zaman görünür.
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screen,
                  AppSpacing.s,
                  AppSpacing.screen,
                  AppSpacing.s,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: c.breakRing,
                        foregroundColor: c.onPrimary,
                      ),
                      onPressed: finished ? ctrl.start : ctrl.backToIdle,
                      child: Text(
                        finished ? l10n.startNextFocus : l10n.endBreak,
                      ),
                    ),
                    if (finished) ...[
                      const SizedBox(height: AppSpacing.s),
                      TextButton(
                        onPressed: ctrl.backToIdle,
                        child: Text(l10n.notNow),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Nefes dairesi: 4 sn büyür (al), 4 sn küçülür (ver).
class _Breath extends StatefulWidget {
  const _Breath();

  @override
  State<_Breath> createState() => _BreathState();
}

class _BreathState extends State<_Breath> with SingleTickerProviderStateMixin {
  late final _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _ctrl.stop();
      _ctrl.value = 0.5;
    } else if (!_ctrl.isAnimating) {
      _ctrl.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        final t = Curves.easeInOut.transform(_ctrl.value);
        final size = 120 + 60 * t;
        return Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: c.breathOuter,
                shape: BoxShape.circle,
              ),
            ),
            Container(
              width: size * 0.68,
              height: size * 0.68,
              decoration: BoxDecoration(
                color: c.breathInner,
                shape: BoxShape.circle,
              ),
            ),
            Text(
              context.l10n.breathe,
              style: AppTypography.body.copyWith(
                color: c.breakColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        );
      },
    );
  }
}
