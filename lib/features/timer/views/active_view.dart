import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/audio/sounds.dart';
import '../../../core/format.dart';
import '../../../core/layout.dart';
import '../../../core/settings/settings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/pills.dart';
import '../../../core/widgets/tick_builder.dart';
import '../../../data/repositories/farm_repository.dart';
import '../../../data/repositories/tag_repository.dart';
import '../../../l10n/l10n.dart';
import '../../farm/art/farm_palette.dart';
import '../../farm/farm_model.dart';
import '../../farm/farm_names.dart';
import '../../farm/farm_outlook.dart';
import '../../farm/farm_scene.dart';
import '../../farm/farm_thing_view.dart';
import '../../farm/farm_work.dart';
import '../../forest/art/forest_palette.dart';
import '../focus_controller.dart';
import '../sheets/give_up_sheet.dart';
import '../sheets/sound_sheet.dart';

/// Aktif odak seansı: arkada çalışan çiftlik, üstünde süre ve yaklaşan
/// ürünler. Çiftliğe dokunulmaz; toplamak molaya kalır.
class ActiveView extends ConsumerStatefulWidget {
  const ActiveView({super.key, required this.state});

  /// Bu ekranın gösterdiği durum. Geçişte kaybolan ekran son hâlini korur;
  /// sağlayıcıyı kendisi izlerse boşalmış seansla çizilirdi.
  final FocusState state;

  @override
  ConsumerState<ActiveView> createState() => _ActiveViewState();
}

class _ActiveViewState extends ConsumerState<ActiveView> {
  /// Harita bu aralıkla büyür; her saniye yeniden hazırlanmasın.
  static const _step = 10;

  /// Seans başındaki çiftlik. Seans bitince kayıt da ilerler; o an iki kez
  /// büyümüş görünmesin diye baştaki hâli saklanır.
  FarmState? _start;
  FarmState? _shown;
  int _shownStep = -1;

  FarmState _farmAt(FarmState start, Duration elapsed) {
    final step = elapsed.inSeconds ~/ _step;
    if (step != _shownStep) {
      _shownStep = step;
      _shown = start.grow(Duration(seconds: step * _step));
    }
    return _shown!;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final state = widget.state;
    final ctrl = ref.read(focusControllerProvider.notifier);
    final settings = ref.watch(settingsProvider);
    final session = state.session!;
    final tags = ref.watch(activeTagsProvider).value ?? const [];
    final tag = tags.where((t) => t.id == session.tagId).firstOrNull;
    final total = settings.longBreakEvery;
    final hasSounds =
        (ref.watch(soundLibraryProvider).value?.ambientSounds ?? const [])
            .isNotEmpty;
    final ambient = ref.watch(activeAmbientProvider);
    final farm = _start ??= ref.watch(farmProvider).value;
    final wide = context.sideBySide;
    const onScene = FarmPalette.signText;
    const shade = ForestPalette.night;

    Future<void> giveUp() async {
      if (settings.haptics) {
        await HapticFeedback.lightImpact();
        await Future<void>.delayed(const Duration(milliseconds: 120));
        await HapticFeedback.lightImpact();
      }
      await ctrl.wither();
    }

    Future<void> endEarly(Duration elapsed) async {
      final choice = await askEndEarly(context, elapsed);
      if (choice == EndChoice.finish) await ctrl.finish();
      if (choice == EndChoice.giveUp) await giveUp();
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: ColoredBox(
        color: shade,
        child: TickBuilder(
          onTick: ctrl.tick,
          builder: (context, now) {
            final timer = state.timer!;
            final elapsed = timer.elapsed(now);
            final shown = timer.isStopwatch ? elapsed : timer.remaining(now)!;
            final scene = farm == null
                ? const SizedBox()
                : ExcludeSemantics(
                    child: IgnorePointer(
                      child: ClipRect(
                        child: FarmScene(
                          farm: _farmAt(farm, elapsed),
                          calm: true,
                          top: wide ? 0 : context.mapTop,
                          night:
                              Theme.of(context).brightness == Brightness.dark,
                        ),
                      ),
                    ),
                  );
            final panel = SafeArea(
              right: !wide,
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
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Column(
                          children: [
                            const SizedBox(height: AppSpacing.l),
                            SelectPill(
                              showChevron: false,
                              onTap: null,
                              leading: tag == null
                                  ? null
                                  : ColorDot(color: tagColors[tag.colorIndex]),
                              label: [
                                tag?.name ?? l10n.noTag,
                                if (!timer.isStopwatch)
                                  l10n.focusOf(state.cyclePosition + 1, total),
                              ].join(' · '),
                            ),
                            const SizedBox(height: AppSpacing.xl),
                            Text(
                              l10n.focusFarmWorking,
                              textAlign: TextAlign.center,
                              style: AppTypography.body.copyWith(
                                color: onScene,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Semantics(
                              liveRegion: true,
                              label: timer.isStopwatch
                                  ? l10n.minutesElapsedA11y(shown.inMinutes)
                                  : l10n.minutesLeftA11y(
                                      (shown.inSeconds / 60).ceil(),
                                    ),
                              excludeSemantics: true,
                              child: Text(
                                formatClock(shown),
                                style: AppTypography.timer.copyWith(
                                  color: onScene,
                                ),
                              ),
                            ),
                            if (timer.progress(now) case final p?) ...[
                              const SizedBox(height: AppSpacing.s),
                              SizedBox(
                                width: 220,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.chip,
                                  ),
                                  child: LinearProgressIndicator(
                                    value: p.clamp(0, 1).toDouble(),
                                    minHeight: 8,
                                    color: c.coin,
                                    backgroundColor: onScene.withValues(
                                      alpha: 0.3,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const SizedBox(height: AppSpacing.xl),
                            if (hasSounds) ...[
                              Center(
                                child: SelectPill(
                                  leading: Icon(
                                    Icons.music_note_rounded,
                                    size: 18,
                                    color: ambient == null
                                        ? c.textSecondary
                                        : c.primary,
                                  ),
                                  label: ambient == null
                                      ? l10n.soundPillOff
                                      : l10n.soundPillOn(
                                          ambientName(l10n, ambient),
                                        ),
                                  onTap: () => showSoundSheet(context, ref),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.m),
                            ],
                            if (farm != null) _Soon(farm.outlookAfter(elapsed)),
                            if (timer.isStopwatch) ...[
                              const SizedBox(height: AppSpacing.l),
                              FilledButton(
                                onPressed: ctrl.finish,
                                child: Text(l10n.finish),
                              ),
                            ],
                            const SizedBox(height: AppSpacing.l),
                            Text(
                              context.isTablet
                                  ? l10n.lockNoteTablet
                                  : l10n.lockNote,
                              textAlign: TextAlign.center,
                              style: AppTypography.small.copyWith(
                                color: onScene.withValues(alpha: 0.85),
                              ),
                            ),
                            TextButton(
                              style: TextButton.styleFrom(
                                foregroundColor: onScene,
                              ),
                              onPressed: () async {
                                if (!timer.isStopwatch) {
                                  await endEarly(elapsed);
                                } else if (await confirmGiveUp(context)) {
                                  await giveUp();
                                }
                              },
                              child: Text(
                                timer.isStopwatch ? l10n.giveUp : l10n.endEarly,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
            // Yatay iPad: zamanlayıcı solda, çiftlik sağda açık durur.
            if (wide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(width: timerColumnWidth, child: panel),
                  Expanded(child: scene),
                ],
              );
            }
            return Stack(
              fit: StackFit.expand,
              children: [
                scene,
                IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [0, 0.36, 0.6, 1],
                        colors: [
                          shade.withValues(alpha: 0.86),
                          shade.withValues(alpha: 0.7),
                          shade.withValues(alpha: 0.24),
                          shade.withValues(alpha: 0.88),
                        ],
                      ),
                    ),
                  ),
                ),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: panel,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Hazır olan ve en yakında hazır olacak üç ürün.
class _Soon extends StatelessWidget {
  const _Soon(this.items);
  final List<ProductOutlook> items;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: AppSpacing.s,
      runSpacing: AppSpacing.s,
      children: [
        for (final o in items.take(3))
          Semantics(
            label: [
              productName(l10n, o.product),
              o.ready > 0 ? l10n.focusReadyNow : l10n.minutes(o.minutesLeft),
            ].join(', '),
            excludeSemantics: true,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.m,
                vertical: AppSpacing.s,
              ),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(AppRadius.button),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox.square(
                    dimension: 28,
                    child: FarmIcon(o.product.icon),
                  ),
                  const SizedBox(width: AppSpacing.s),
                  if (o.ready > 0)
                    Icon(Icons.check_circle_rounded, size: 20, color: c.primary)
                  else
                    Text(
                      l10n.minutes(o.minutesLeft),
                      style: AppTypography.small.copyWith(
                        color: c.text,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
