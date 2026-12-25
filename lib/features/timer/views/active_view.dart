import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/audio/sounds.dart';
import '../../../core/format.dart';
import '../../../core/settings/settings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/pills.dart';
import '../../../core/widgets/ring.dart';
import '../../../core/widgets/tick_builder.dart';
import '../../../data/repositories/tag_repository.dart';
import '../../../l10n/l10n.dart';
import '../../forest/species.dart';
import '../../forest/tree_view.dart';
import '../focus_controller.dart';
import '../sheets/give_up_sheet.dart';
import '../sheets/sound_sheet.dart';

/// Aktif odak seansı: yalnızca süre, halka, büyüyen ağaç ve vazgeç.
class ActiveView extends ConsumerWidget {
  const ActiveView({super.key, required this.state});

  /// Bu ekranın gösterdiği durum. Geçişte kaybolan ekran son hâlini korur;
  /// sağlayıcıyı kendisi izlerse boşalmış seansla çizilirdi.
  final FocusState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.colors;
    final ctrl = ref.read(focusControllerProvider.notifier);
    final settings = ref.watch(settingsProvider);
    final session = state.session!;
    final tags = ref.watch(activeTagsProvider).value ?? const [];
    final tag = tags.where((t) => t.id == session.tagId).firstOrNull;
    final treeName = speciesName(l10n, session.speciesId);
    final total = settings.longBreakEvery;
    final hasSounds =
        (ref.watch(soundLibraryProvider).value?.ambientSounds ?? const [])
            .isNotEmpty;
    final ambient = ref.watch(activeAmbientProvider);

    Future<void> giveUp() async {
      if (await confirmGiveUp(context)) {
        if (settings.haptics) {
          await HapticFeedback.lightImpact();
          await Future<void>.delayed(const Duration(milliseconds: 120));
          await HapticFeedback.lightImpact();
        }
        await ctrl.wither(WitherReason.gaveUp);
      }
    }

    return TickBuilder(
      onTick: ctrl.tick,
      builder: (context, now) {
        final timer = state.timer!;
        final shown = timer.isStopwatch
            ? timer.elapsed(now)
            : timer.remaining(now)!;
        return LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                      if (!timer.isStopwatch) ...[
                        const SizedBox(height: AppSpacing.m),
                        CycleDots(done: state.cyclePosition, total: total),
                      ],
                      if (hasSounds) ...[
                        const SizedBox(height: AppSpacing.m),
                        SelectPill(
                          leading: Icon(
                            Icons.music_note_rounded,
                            size: 18,
                            color: ambient == null
                                ? c.textSecondary
                                : c.primary,
                          ),
                          label: ambient == null
                              ? l10n.soundPillOff
                              : l10n.soundPillOn(ambientName(l10n, ambient)),
                          onTap: () => showSoundSheet(context, ref),
                        ),
                      ],
                    ],
                  ),
                  Column(
                    children: [
                      const SizedBox(height: AppSpacing.xl),
                      TimerRing(
                        progress: timer.progress(now) ?? 0,
                        color: c.primary,
                        trackColor: c.line,
                        child: TreeView(
                          speciesId: session.speciesId,
                          stage: timer.stage(now),
                          size: 170,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.l),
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
                          style: AppTypography.timer,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        l10n.treeGrowing(treeName),
                        style: AppTypography.body.copyWith(
                          color: c.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: AppSpacing.xl),
                      if (timer.isStopwatch) ...[
                        FilledButton(
                          onPressed: ctrl.finishStopwatch,
                          child: Text(l10n.finish),
                        ),
                        const SizedBox(height: AppSpacing.m),
                      ],
                      Text(
                        l10n.lockNote,
                        textAlign: TextAlign.center,
                        style: AppTypography.small.copyWith(
                          color: c.textSecondary,
                        ),
                      ),
                      TextButton(
                        style: TextButton.styleFrom(foregroundColor: c.error),
                        onPressed: giveUp,
                        child: Text(l10n.giveUp),
                      ),
                      const SizedBox(height: AppSpacing.s),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Pomodoro döngüsü noktaları.
class CycleDots extends StatelessWidget {
  const CycleDots({
    super.key,
    required this.done,
    required this.total,
    this.color,
  });

  final int done;
  final int total;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final active = color ?? c.primary;
    return ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < total; i++)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: i == done ? 22 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: i <= done ? active : c.line,
                borderRadius: BorderRadius.circular(AppRadius.chip),
              ),
            ),
        ],
      ),
    );
  }
}
