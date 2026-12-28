import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/blocking/app_blocking.dart';
import '../../../core/format.dart';
import '../../../core/layout.dart';
import '../../../core/notifications/notifications.dart';
import '../../../core/router.dart';
import '../../../core/rules/game_rules.dart';
import '../../../core/settings/settings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/pills.dart';
import '../../../data/repositories/progress_repository.dart';
import '../../../data/repositories/session_repository.dart';
import '../../../data/repositories/tag_repository.dart';
import '../../../l10n/l10n.dart';
import '../focus_controller.dart';
import '../sheets/duration_sheet.dart';
import '../sheets/tag_sheets.dart';
import 'session_plan.dart';

const _quickMinutes = [15, 25, 45, 60];

/// Odak ekranı (boşta).
class IdleView extends ConsumerWidget {
  const IdleView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.colors;
    final settings = ref.watch(settingsProvider);
    final settingsCtrl = ref.read(settingsProvider.notifier);
    final progress = ref.watch(progressProvider).value;
    final today = ref.watch(todayFocusProvider).value ?? Duration.zero;
    final hasAny = ref.watch(hasSessionsProvider).value ?? true;
    final tags = ref.watch(activeTagsProvider).value ?? const [];
    final tag = tags.where((t) => t.id == settings.tagId).firstOrNull;
    final streak = progress == null
        ? 0
        : visibleStreak(
            StreakState(
              current: progress.currentStreak,
              best: progress.bestStreak,
              freezes: progress.streakFreezes,
              lastFocusDate: progress.lastFocusDate,
            ),
            ref.watch(todayProvider),
          );
    final goal = progress?.dailyGoalMinutes ?? defaultDailyGoal;
    final custom = !_quickMinutes.contains(settings.focusMinutes);

    void set(AppSettings next) => settingsCtrl.update(next);

    Future<void> start() async {
      await _askNotificationsOnce(context, ref);
      if (settings.haptics) HapticFeedback.lightImpact();
      await ref.read(focusControllerProvider.notifier).start();
    }

    // Liste uzasa da başlat düğmesi hep ekranda kalır.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppSpacing.l),
                // Üst satır: bugün, seri, coin.
                Row(
                  children: [
                    Expanded(
                      child: hasAny
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.today,
                                  style: AppTypography.small.copyWith(
                                    color: c.textSecondary,
                                  ),
                                ),
                                Text(
                                  formatMinutes(l10n, today.inMinutes),
                                  style: AppTypography.titleMedium,
                                ),
                              ],
                            )
                          : Text(
                              l10n.focusFirstPrompt,
                              style: AppTypography.body.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ),
                    if (streak > 0) ...[
                      StreakPill(days: streak),
                      const SizedBox(width: AppSpacing.s),
                    ],
                    CoinPill(coins: progress?.coins ?? 0),
                  ],
                ),
                const SizedBox(height: AppSpacing.m),
                _GoalBar(done: today.inMinutes, goal: goal),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  settings.stopwatchMode
                      ? formatClock(Duration.zero)
                      : formatClock(Duration(minutes: settings.focusMinutes)),
                  textAlign: TextAlign.center,
                  style: AppTypography.timer.copyWith(
                    fontSize: 56,
                    height: 64 / 56,
                  ),
                ),
                const SizedBox(height: AppSpacing.m),
                // Süre çipleri (kronometrede gizli).
                if (!settings.stopwatchMode)
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: AppSpacing.s,
                    runSpacing: AppSpacing.s,
                    children: [
                      for (final m in _quickMinutes)
                        ChoiceChip(
                          label: Text('$m'),
                          selected: settings.focusMinutes == m,
                          showCheckmark: false,
                          onSelected: (_) =>
                              set(settings.copyWith(focusMinutes: m)),
                        ),
                      ChoiceChip(
                        label: Text(
                          custom
                              ? l10n.minutes(settings.focusMinutes)
                              : l10n.custom,
                        ),
                        selected: custom,
                        showCheckmark: false,
                        onSelected: (_) async {
                          final m = await pickFocusMinutes(
                            context,
                            settings.focusMinutes,
                          );
                          if (m != null) {
                            set(settings.copyWith(focusMinutes: m));
                          }
                        },
                      ),
                    ],
                  ),
                const SizedBox(height: AppSpacing.l),
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.s,
                  runSpacing: AppSpacing.s,
                  children: [
                    SegmentedButton<bool>(
                      showSelectedIcon: false,
                      segments: [
                        ButtonSegment(
                          value: false,
                          label: FitText(l10n.modePomodoro),
                        ),
                        ButtonSegment(
                          value: true,
                          label: FitText(l10n.modeStopwatch),
                        ),
                      ],
                      selected: {settings.stopwatchMode},
                      onSelectionChanged: (v) =>
                          set(settings.copyWith(stopwatchMode: v.first)),
                    ),
                    SelectPill(
                      leading: tag == null
                          ? null
                          : ColorDot(color: tagColors[tag.colorIndex]),
                      label: tag?.name ?? l10n.noTag,
                      onTap: () => showTagPicker(context),
                    ),
                    if (ref.watch(blockingAvailableProvider))
                      const _BlockingPill(),
                  ],
                ),
                const SizedBox(height: AppSpacing.l),
                SessionPlan(
                  minutes: settings.stopwatchMode
                      ? null
                      : settings.focusMinutes,
                ),
                const SizedBox(height: AppSpacing.l),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screen,
            AppSpacing.s,
            AppSpacing.screen,
            AppSpacing.l,
          ),
          child: Semantics(
            label: l10n.startA11y(
              settings.stopwatchMode ? 0 : settings.focusMinutes,
              tag?.name ?? l10n.noTag,
            ),
            excludeSemantics: true,
            button: true,
            child: FilledButton(onPressed: start, child: Text(l10n.start)),
          ),
        ),
      ],
    );
  }
}

/// Uygulama engellemenin durumu; dokununca engelleme ekranı açılır.
class _BlockingPill extends ConsumerWidget {
  const _BlockingPill();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.colors;
    final status = ref.watch(blockingStatusProvider).value;
    if (status == null) return const SizedBox();
    final sel = status.selection;
    final ready = status.authorized && !sel.isEmpty;
    final on = ready && ref.watch(blockingActiveProvider);
    return SelectPill(
      leading: Icon(
        Icons.block_rounded,
        size: 18,
        color: on ? c.primary : c.textSecondary,
      ),
      label: switch (sel) {
        _ when !ready => l10n.focusBlockSetUp,
        _ when !on => l10n.focusBlockOff,
        BlockingSelection(:final apps, categories: 0, domains: 0) =>
          l10n.focusBlockApps(apps),
        BlockingSelection(apps: 0, :final categories, domains: 0) =>
          l10n.focusBlockCategories(categories),
        _ => l10n.focusBlockOn,
      },
      showChevron: false,
      onTap: () => context.go(AppRoutes.focusBlocking),
    );
  }
}

class _GoalBar extends StatelessWidget {
  const _GoalBar({required this.done, required this.goal});
  final int done;
  final int goal;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.dailyGoal(done, goal),
          style: AppTypography.small.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: AppSpacing.xs),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.chip),
          child: LinearProgressIndicator(
            value: goal == 0 ? 0 : (done / goal).clamp(0, 1),
            minHeight: 8,
            color: c.primary,
            backgroundColor: c.line,
          ),
        ),
      ],
    );
  }
}

/// Bildirim izni ilk seans başlarken bir kez istenir: önce uygulamanın kendi
/// açıklaması, kullanıcı "Evet" derse sistem penceresi.
Future<void> _askNotificationsOnce(BuildContext context, WidgetRef ref) async {
  const key = 'notifPrimerShown';
  final prefs = ref.read(sharedPreferencesProvider);
  if (prefs.getBool(key) ?? false) return;
  await prefs.setBool(key, true);
  if (!context.mounted) return;
  final l10n = context.l10n;
  final yes = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.notifPrimerTitle),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.notNow),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.notifPrimerYes),
        ),
      ],
    ),
  );
  if (yes == true) await LocalFocusNotifications.requestPermission();
}
