import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/router.dart';
import '../../core/settings/settings.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/pills.dart';
import '../../data/database/app_database.dart';
import '../../data/repositories/forest_repository.dart';
import '../../data/repositories/progress_repository.dart';
import '../../data/repositories/session_repository.dart';
import '../../l10n/l10n.dart';
import '../timer/focus_timer.dart';
import '../timer/sheets/tree_picker_sheet.dart';
import 'forest_model.dart';
import 'forest_scene.dart';
import 'session_detail_sheet.dart';
import 'share_image.dart';

typedef _Range = ({DateTime from, DateTime to});

final _sessionsProvider = StreamProvider.family<List<Session>, _Range>(
  (ref, r) => ref.watch(forestRepositoryProvider).watchSessions(r.from, r.to),
);

const _seenKey = 'forest.seenCreatures';
const _droppedKey = 'forest.lastDropped';

/// Orman ekranı: dönem seçici, canlı izometrik orman ve özet.
class ForestScreen extends ConsumerStatefulWidget {
  const ForestScreen({super.key});

  @override
  ConsumerState<ForestScreen> createState() => _ForestScreenState();
}

class _ForestScreenState extends ConsumerState<ForestScreen> {
  PeriodKind _kind = PeriodKind.week;
  Period? _period;
  String? _dropId;

  Period _current(DateTime now) =>
      _period ??
      Period.containing(_kind, now, firstWeekday: _firstWeekday(context));

  int _firstWeekday(BuildContext context) {
    final i = MaterialLocalizations.of(context).firstDayOfWeekIndex;
    return i == 0 ? 7 : i;
  }

  void _select(PeriodKind kind, DateTime anchor) => setState(() {
    _kind = kind;
    _period = Period.containing(
      kind,
      anchor,
      firstWeekday: _firstWeekday(context),
    );
  });

  bool _visible = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Sekmeye dönünce (arka planda dikilen ağaç için) bir kez daha bak.
    final visible = TickerMode.valuesOf(context).enabled;
    if (visible && !_visible) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final period = _current(ref.read(clockProvider)());
        if (period.kind == PeriodKind.year) return;
        final range = (from: period.start, to: period.end);
        final v = ref.read(_sessionsProvider(range)).value;
        if (v != null) _afterData(forestFrom(v));
      });
    }
    _visible = visible;
  }

  /// Yeni canlı ilk kez gelince baloncuk; son dikilen ağaç yerine düşer.
  void _afterData(ForestData data) {
    if (!TickerMode.valuesOf(context).enabled) return;
    final prefs = ref.read(sharedPreferencesProvider);
    final l10n = context.l10n;

    final newest = data.trees.where((t) => !t.withered).lastOrNull;
    if (newest != null && prefs.getString(_droppedKey) != newest.session.id) {
      prefs.setString(_droppedKey, newest.session.id);
      setState(() => _dropId = newest.session.id);
    }

    final seen = prefs.getStringList(_seenKey) ?? const [];
    final groups = {for (final c in creaturesFor(data.liveTrees)) _group(c)}
        .where((g) => !seen.contains(g))
        .toList();
    if (groups.isEmpty) return;
    prefs.setStringList(_seenKey, [...seen, ...groups]);
    final message = switch (groups.last) {
      'flowers' => l10n.creatureFlowers,
      'butterfly' => l10n.creatureNew,
      'bee' => l10n.creatureBee,
      'pond' => l10n.creaturePond,
      _ => l10n.creatureBirds,
    };
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _share(
    BuildContext context,
    Period period,
    ForestData data,
    DateTime now,
  ) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final box = context.findRenderObject() as RenderBox?;
    final current = period.contains(now);
    final label = !current
        ? formatPeriod(period, locale)
        : switch (period.kind) {
            PeriodKind.day => l10n.shareToday,
            PeriodKind.week => l10n.shareThisWeek,
            _ => l10n.shareThisMonth,
          };
    return shareForest(
      data: data,
      baseGrid: period.baseGrid,
      caption: l10n.shareCaption(
        data.planted,
        label,
        formatMinutes(l10n, data.focus.inMinutes),
      ),
      wordmark: l10n.appName.toLowerCase(),
      origin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
    );
  }

  static String _group(Creature c) => switch (c) {
    Creature.flowers => 'flowers',
    Creature.orangeButterfly || Creature.blueButterfly => 'butterfly',
    Creature.bee || Creature.secondBee => 'bee',
    Creature.pond => 'pond',
    Creature.birds => 'birds',
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final now = ref.watch(clockProvider)();
    final period = _current(now);
    final coins = ref.watch(progressProvider).value?.coins ?? 0;
    final hasAny = ref.watch(hasSessionsProvider).value ?? true;
    final range = (from: period.start, to: period.end);
    final sessions = ref.watch(_sessionsProvider(range)).value ?? const [];
    final data = forestFrom(sessions);
    final night =
        isNight(now) || Theme.of(context).brightness == Brightness.dark;
    final locale = Localizations.localeOf(context).toLanguageTag();

    ref.listen(_sessionsProvider(range), (_, next) {
      final v = next.value;
      if (v != null && period.kind != PeriodKind.year) {
        _afterData(forestFrom(v));
      }
    });

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          AppSpacing.l,
          AppSpacing.screen,
          AppSpacing.xl,
        ),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(l10n.tabForest, style: AppTypography.titleLarge),
              ),
              CoinPill(coins: coins),
            ],
          ),
          const SizedBox(height: AppSpacing.l),
          SegmentedButton<PeriodKind>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: PeriodKind.day, label: Text(l10n.periodDay)),
              ButtonSegment(
                value: PeriodKind.week,
                label: Text(l10n.periodWeek),
              ),
              ButtonSegment(
                value: PeriodKind.month,
                label: Text(l10n.periodMonth),
              ),
              ButtonSegment(
                value: PeriodKind.year,
                label: Text(l10n.periodYear),
              ),
            ],
            selected: {period.kind},
            onSelectionChanged: (s) => _select(s.first, now),
          ),
          const SizedBox(height: AppSpacing.s),
          Row(
            children: [
              IconButton(
                tooltip: l10n.previousPeriod,
                icon: const Icon(Icons.chevron_left_rounded),
                onPressed: () => setState(() => _period = period.previous),
              ),
              Expanded(
                child: Text(
                  formatPeriod(period, locale),
                  textAlign: TextAlign.center,
                  style: AppTypography.body.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                tooltip: l10n.nextPeriod,
                icon: const Icon(Icons.chevron_right_rounded),
                onPressed: period.next.start.isAfter(now)
                    ? null
                    : () => setState(() => _period = period.next),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s),
          if (period.kind == PeriodKind.year)
            _YearGrid(
              year: period.start.year,
              night: night,
              onMonth: (m) => _select(PeriodKind.month, m),
            )
          else
            Semantics(
              label: l10n.forestA11y(data.planted, data.withered),
              child: Container(
                height: 320,
                decoration: BoxDecoration(
                  color: c.scene,
                  borderRadius: BorderRadius.circular(24),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: InteractiveViewer(
                        minScale: 1,
                        maxScale: 2.5,
                        child: ForestScene(
                          data: data,
                          baseGrid: period.baseGrid,
                          night: night,
                          dropTreeId: _dropId,
                          onTreeTap: (t) => showSessionDetail(context, t),
                        ),
                      ),
                    ),
                    if (!hasAny)
                      Positioned(
                        left: AppSpacing.l,
                        right: AppSpacing.l,
                        bottom: AppSpacing.l,
                        child: Column(
                          children: [
                            Text(
                              l10n.forestEmpty,
                              textAlign: TextAlign.center,
                              style: AppTypography.titleMedium,
                            ),
                            const SizedBox(height: AppSpacing.m),
                            FilledButton(
                              onPressed: () => context.go(AppRoutes.focus),
                              child: Text(l10n.plantFirstTree),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: AppSpacing.l),
          if (period.kind != PeriodKind.year)
            Row(
              children: [
                _SummaryCard(value: '${data.planted}', label: l10n.statPlanted),
                const SizedBox(width: AppSpacing.cardGap),
                _SummaryCard(
                  value: '${data.withered}',
                  label: l10n.statWithered,
                ),
                const SizedBox(width: AppSpacing.cardGap),
                _SummaryCard(
                  value: formatMinutes(l10n, data.focus.inMinutes),
                  label: l10n.statFocusTime,
                ),
              ],
            ),
          const SizedBox(height: AppSpacing.l),
          Row(
            children: [
              if (period.kind != PeriodKind.year && data.trees.isNotEmpty) ...[
                Expanded(
                  child: Builder(
                    builder: (context) => OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(48, 52),
                      ),
                      onPressed: () => _share(context, period, data, now),
                      icon: const Icon(Icons.ios_share_rounded),
                      label: Text(l10n.share),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.cardGap),
              ],
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(48, 52),
                  ),
                  onPressed: () => showTreePicker(context),
                  icon: const Icon(Icons.park_outlined),
                  label: Text(l10n.treeCollection),
                ),
              ),
            ],
          ),
          if (period.kind != PeriodKind.year && data.trees.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.m),
            Text(
              l10n.forestHint,
              textAlign: TextAlign.center,
              style: AppTypography.small.copyWith(color: c.textSecondary),
            ),
          ],
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.m,
          vertical: AppSpacing.m,
        ),
        decoration: BoxDecoration(
          color: c.surface,
          border: Border.all(color: c.line),
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(value, style: AppTypography.titleMedium),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              label,
              style: AppTypography.small.copyWith(color: c.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

/// Yıl görünümü: 12 küçük aylık arazi; birine dokununca o ay açılır.
class _YearGrid extends ConsumerWidget {
  const _YearGrid({
    required this.year,
    required this.night,
    required this.onMonth,
  });

  final int year;
  final bool night;
  final ValueChanged<DateTime> onMonth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final range = (from: DateTime(year), to: DateTime(year + 1));
    final sessions = ref.watch(_sessionsProvider(range)).value ?? const [];
    final byMonth = List.generate(12, (_) => <Session>[]);
    for (final s in sessions) {
      byMonth[s.startedAt.month - 1].add(s);
    }
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: AppSpacing.s,
      crossAxisSpacing: AppSpacing.s,
      childAspectRatio: 0.9,
      children: [
        for (var m = 0; m < 12; m++)
          Semantics(
            button: true,
            label: DateFormat.yMMMM(locale).format(DateTime(year, m + 1)),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => onMonth(DateTime(year, m + 1)),
              child: Container(
                decoration: BoxDecoration(
                  color: c.scene,
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.all(AppSpacing.xs),
                child: Column(
                  children: [
                    Text(
                      DateFormat.MMM(locale).format(DateTime(year, m + 1)),
                      style: AppTypography.small,
                    ),
                    Expanded(
                      child: ForestScene(
                        data: forestFrom(byMonth[m]),
                        baseGrid: 10,
                        night: night,
                        interactive: false,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
