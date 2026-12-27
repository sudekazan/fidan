import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/rules/game_rules.dart';
import '../../core/theme/app_colors.dart';
import '../../core/layout.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/cards.dart';
import '../../core/widgets/period_selector.dart';
import '../../data/database/app_database.dart';
import '../../data/repositories/session_repository.dart';
import '../../data/repositories/progress_repository.dart';
import '../../data/repositories/tag_repository.dart';
import '../../l10n/l10n.dart';
import '../../core/period.dart';
import '../timer/focus_timer.dart';
import '../pro/paywall_screen.dart';
import '../pro/pro_badge.dart';
import '../pro/pro_controller.dart';
import 'csv_export.dart';
import 'stats_model.dart';

/// İstatistik (belge 7): ne kadar, neye, ne zaman odaklandım?
/// Ücretsiz sürüm son 30 günü gösterir; tüm geçmiş, ısı haritası ve CSV Pro.
class StatsScreen extends ConsumerStatefulWidget {
  const StatsScreen({super.key});

  @override
  ConsumerState<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends ConsumerState<StatsScreen> {
  PeriodKind _kind = PeriodKind.week;
  Period? _period;

  Period _current(DateTime now) =>
      _period ??
      Period.containing(_kind, now, firstWeekday: firstWeekdayOf(context));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    // Gün değişince yenilensin.
    ref.watch(todayProvider);
    final now = ref.watch(clockProvider)();
    final period = _current(now);
    final first = firstWeekdayOf(context);
    final hasAny = ref.watch(hasSessionsProvider).value ?? true;
    final isPro = ref.watch(isProProvider);
    final showPro = ref.watch(proVisibleProvider);
    final today = DateTime(now.year, now.month, now.day);
    // Ücretsiz sürümün gördüğü ilk gün (bugünle birlikte 30 gün).
    final cutoff = today.subtract(const Duration(days: freeStatsDays - 1));

    List<Session> sessionsIn(DateTime from, DateTime to) {
      if (!isPro && from.isBefore(cutoff)) from = cutoff;
      if (!to.isAfter(from)) return const [];
      return ref.watch(sessionsInRangeProvider((from: from, to: to))).value ??
          const [];
    }

    final stats = PeriodStats.from(
      period,
      sessionsIn(period.start, period.end),
    );
    // Süren dönem, öncekinin aynı noktasına kadarki kısmıyla kıyaslanır.
    final until = period.previousUntil(now);
    final previous = PeriodStats.from(period.previous, [
      for (final s in sessionsIn(period.previous.start, period.previous.end))
        if (s.startedAt.isBefore(until)) s,
    ]);
    final hours = productiveHours(
      sessionsIn(
        today.subtract(const Duration(days: 29)),
        today.add(const Duration(days: 1)),
      ),
      now,
      firstWeekday: first,
    );
    final tags = {
      for (final t in ref.watch(allTagsProvider).value ?? const <Tag>[])
        t.id: t,
    };
    final progress = ref.watch(progressProvider).value;
    final current = progress == null
        ? 0
        : visibleStreak(
            StreakState(
              current: progress.currentStreak,
              best: progress.bestStreak,
              freezes: progress.streakFreezes,
              lastFocusDate: progress.lastFocusDate,
            ),
            now,
          );

    // Önceki dönem kısmen 30 günün dışındaysa kıyas yanıltır: gösterilmez.
    final locked = !isPro && period.start.isBefore(cutoff);
    final change = !isPro && period.previous.start.isBefore(cutoff)
        ? null
        : changePercent(stats.focusMinutes, previous.focusMinutes);
    final rate = stats.completionRate;

    return SafeArea(
      child: ListView(
        padding: context.pagePadding(top: AppSpacing.l, bottom: AppSpacing.xl),
        children: [
          Semantics(
            header: true,
            child: Text(l10n.tabStats, style: AppTypography.titleLarge),
          ),
          const SizedBox(height: AppSpacing.l),
          PeriodSelector(
            period: period,
            now: now,
            onKind: (k) => setState(() {
              _kind = k;
              _period = Period.containing(k, now, firstWeekday: first);
            }),
            onPeriod: (p) => setState(() => _period = p),
          ),
          const SizedBox(height: AppSpacing.m),
          if (!hasAny)
            FidanCard(
              child: Text(
                l10n.statsEmpty,
                textAlign: TextAlign.center,
                style: AppTypography.body.copyWith(color: c.textSecondary),
              ),
            )
          else ...[
            if (locked) ...[
              _ProLock(
                text: showPro
                    ? l10n.statsProLocked
                    : l10n.statsWindow(freeStatsDays),
                offer: showPro,
              ),
              const SizedBox(height: AppSpacing.cardGap),
            ],
            StatRow(
              children: [
                StatCard(
                  value: formatMinutes(l10n, stats.focusMinutes),
                  label: l10n.statFocusTime,
                  detail: change == null
                      ? null
                      : change >= 0
                      ? l10n.changeUp(change)
                      : l10n.changeDown(-change),
                ),
                StatCard(
                  value: '${stats.completed}',
                  label: l10n.statCompleted,
                  detail: rate == null
                      ? null
                      : l10n.completionRate((rate * 100).round()),
                ),
                StatCard(
                  value: l10n.daysCount(progress?.bestStreak ?? 0),
                  label: l10n.statBestStreak,
                  detail: l10n.streakNow(l10n.daysCount(current)),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.cardGap),
            _Section(
              title: l10n.statsTimeline,
              child: Semantics(
                label: l10n.statsChartA11y(
                  formatMinutes(l10n, stats.focusMinutes),
                ),
                child: _Timeline(period: period, stats: stats),
              ),
            ),
            if (stats.tags.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.cardGap),
              _Section(
                title: l10n.statsByTag,
                child: Column(
                  children: [
                    for (final t in stats.tags)
                      _TagRow(share: t, tag: tags[t.tagId]),
                  ],
                ),
              ),
            ],
            if (!isPro && showPro) ...[
              const SizedBox(height: AppSpacing.cardGap),
              _Section(
                title: l10n.statsHours,
                pro: true,
                child: _ProLock(text: l10n.statsHoursLocked, flat: true),
              ),
            ] else if (isPro && hours != null) ...[
              const SizedBox(height: AppSpacing.cardGap),
              _Section(
                title: l10n.statsHours,
                subtitle: l10n.statsHoursHint,
                child: _Heatmap(grid: hours, firstWeekday: first),
              ),
            ],
            if (showPro) const SizedBox(height: AppSpacing.l),
            if (showPro)
              Center(
                child: Builder(
                  builder: (context) => OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                    onPressed: () => _export(context, isPro),
                    icon: const Icon(Icons.ios_share_rounded, size: 18),
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(l10n.exportCsv),
                        if (!isPro) ...[
                          const SizedBox(width: AppSpacing.s),
                          const ProBadge(),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

extension on _StatsScreenState {
  Future<void> _export(BuildContext context, bool isPro) async {
    if (!isPro) {
      await showPaywall(context);
      return;
    }
    final now = ref.read(clockProvider)();
    final sessions = await ref
        .read(sessionRepositoryProvider)
        .watchSessions(DateTime(2000), now.add(const Duration(days: 1)))
        .first;
    final tags = {
      for (final t in ref.read(allTagsProvider).value ?? const <Tag>[]) t.id: t,
    };
    if (!context.mounted) return;
    await shareCsv(context, sessionsCsv(sessions, tags));
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.child,
    this.subtitle,
    this.pro = false,
  });

  final String title;
  final String? subtitle;
  final Widget child;
  final bool pro;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return FidanCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Flexible(
                child: Semantics(
                  header: true,
                  child: Text(title, style: AppTypography.titleMedium),
                ),
              ),
              if (pro) ...[
                const SizedBox(width: AppSpacing.s),
                const ProBadge(),
              ],
            ],
          ),
          if (subtitle != null)
            Text(
              subtitle!,
              style: AppTypography.small.copyWith(color: c.textSecondary),
            ),
          const SizedBox(height: AppSpacing.l),
          child,
        ],
      ),
    );
  }
}

/// Pro'ya yönlendiren kilit kartı (ücretsiz sınırın dışı).
class _ProLock extends StatelessWidget {
  const _ProLock({required this.text, this.flat = false, this.offer = true});

  final String text;

  /// Bir bölümün içindeyse kart çerçevesi çizilmez.
  final bool flat;

  /// "Pro'ya geç" düğmesi görünsün mü?
  final bool offer;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final body = Row(
      children: [
        Icon(Icons.lock_outline_rounded, color: c.textSecondary),
        const SizedBox(width: AppSpacing.m),
        Expanded(
          child: Text(
            text,
            style: AppTypography.small.copyWith(color: c.textSecondary),
          ),
        ),
        if (offer) ...[
          const SizedBox(width: AppSpacing.s),
          TextButton(
            onPressed: () => showPaywall(context),
            child: Text(context.l10n.getPro),
          ),
        ],
      ],
    );
    return flat ? body : FidanCard(child: body);
  }
}

/// Odak zaman çizelgesi: sütun grafik; dokununca dakika ve seans sayısı.
class _Timeline extends StatelessWidget {
  const _Timeline({required this.period, required this.stats});

  final Period period;
  final PeriodStats stats;

  String _label(BuildContext context, int i) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final s = period.start;
    return switch (period.kind) {
      PeriodKind.day => i % 6 == 0 ? '$i' : '',
      PeriodKind.week => DateFormat.E(
        locale,
      ).format(DateTime(s.year, s.month, s.day + i)),
      PeriodKind.month => i % 7 == 0 ? '${i + 1}' : '',
      PeriodKind.year => DateFormat.MMM(
        locale,
      ).dateSymbols.STANDALONENARROWMONTHS[i],
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final maxMinutes = stats.buckets.fold(0, (m, b) => math.max(m, b.minutes));
    final top = math.max(30, (maxMinutes * 1.15).ceil()).toDouble();
    final n = stats.buckets.length;
    final width = n > 12 ? 6.0 : (n > 7 ? 12.0 : 18.0);
    final small = AppTypography.small.copyWith(
      color: c.textSecondary,
      fontSize: 11,
    );
    return SizedBox(
      height: 180,
      child: BarChart(
        BarChartData(
          maxY: top,
          alignment: BarChartAlignment.spaceAround,
          borderData: FlBorderData(show: false),
          gridData: FlGridData(
            drawVerticalLine: false,
            horizontalInterval: top / 3,
            getDrawingHorizontalLine: (_) =>
                FlLine(color: c.line, strokeWidth: 1),
          ),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            topTitles: const AxisTitles(),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 22,
                getTitlesWidget: (v, meta) => SideTitleWidget(
                  meta: meta,
                  child: Text(_label(context, v.toInt()), style: small),
                ),
              ),
            ),
          ),
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (_) => c.text,
              getTooltipItem: (group, _, rod, _) {
                final b = stats.buckets[group.x];
                return BarTooltipItem(
                  l10n.barTooltip(b.sessions, formatMinutes(l10n, b.minutes)),
                  AppTypography.small.copyWith(color: c.background),
                );
              },
            ),
          ),
          barGroups: [
            for (var i = 0; i < n; i++)
              BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY: stats.buckets[i].minutes.toDouble(),
                    width: width,
                    color: c.primary,
                    borderRadius: BorderRadius.circular(width / 3),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// Etiket dağılımı: etiket renginde yatay çubuk, dakika ve yüzde.
class _TagRow extends StatelessWidget {
  const _TagRow({required this.share, required this.tag});

  final TagShare share;
  final Tag? tag;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final color = tag == null ? c.textSecondary : tagColors[tag!.colorIndex];
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  tag?.name ?? l10n.noTag,
                  style: AppTypography.body.copyWith(color: c.text),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                l10n.tagShare(
                  (share.fraction * 100).round(),
                  formatMinutes(l10n, share.minutes),
                ),
                style: AppTypography.small.copyWith(color: c.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: share.fraction,
              minHeight: 8,
              color: color,
              backgroundColor: c.line,
            ),
          ),
        ],
      ),
    );
  }
}

/// Haftanın günü × saat ısı haritası (7×24).
class _Heatmap extends StatelessWidget {
  const _Heatmap({required this.grid, required this.firstWeekday});

  final List<List<int>> grid;
  final int firstWeekday;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final symbols = DateFormat.E(locale).dateSymbols;
    // DateSymbols: 0 = pazar.
    String dayName(int row, {bool narrow = true}) {
      final weekday = (firstWeekday - 1 + row) % 7 + 1;
      final i = weekday % 7;
      return narrow ? symbols.STANDALONENARROWWEEKDAYS[i] : symbols.WEEKDAYS[i];
    }

    var best = (0, 0, 0);
    for (var r = 0; r < 7; r++) {
      for (var h = 0; h < 24; h++) {
        if (grid[r][h] > best.$3) best = (r, h, grid[r][h]);
      }
    }
    final max = math.max(1, best.$3);
    final small = AppTypography.small.copyWith(
      color: c.textSecondary,
      fontSize: 11,
    );
    return Semantics(
      label: l10n.statsHoursA11y(
        dayName(best.$1, narrow: false),
        '${best.$2.toString().padLeft(2, '0')}:00',
      ),
      excludeSemantics: true,
      child: Column(
        children: [
          for (var r = 0; r < 7; r++)
            Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Row(
                children: [
                  SizedBox(width: 18, child: Text(dayName(r), style: small)),
                  for (var h = 0; h < 24; h++)
                    Expanded(
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: Container(
                          margin: const EdgeInsets.all(1),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(2),
                            color: grid[r][h] == 0
                                ? c.line.withValues(alpha: 0.5)
                                : c.primary.withValues(
                                    alpha: 0.2 + 0.8 * grid[r][h] / max,
                                  ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          Row(
            children: [
              const SizedBox(width: 18),
              for (final h in [0, 6, 12, 18])
                Expanded(child: Text('$h', style: small)),
            ],
          ),
        ],
      ),
    );
  }
}
