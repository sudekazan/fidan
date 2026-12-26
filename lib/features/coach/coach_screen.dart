import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/api.dart';
import '../../core/api/remote_config.dart';
import '../../core/router.dart';
import '../../core/rules/game_rules.dart';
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
import '../account/account_controller.dart';
import '../account/account_widgets.dart';
import '../../core/period.dart';
import '../pro/paywall_screen.dart';
import '../pro/pro_controller.dart';
import '../stats/stats_model.dart';
import '../timer/focus_controller.dart';
import '../timer/focus_timer.dart';
import 'coach_model.dart';

/// Koç adımı süresi (belge 12: 25 dakikalık adımlar).
const coachStepMinutes = 25;

/// Geçen haftanın yorumu; hafta boşsa null. Sunucu haftada bir üretir.
final weeklyReviewProvider = FutureProvider.autoDispose
    .family<WeeklyReview?, ({int firstWeekday, String lang})>((ref, k) async {
      final now = ref.read(clockProvider)();
      final week = Period.containing(
        PeriodKind.week,
        now,
        firstWeekday: k.firstWeekday,
      ).previous;
      final repo = ref.read(sessionRepositoryProvider);
      final sessions = await repo.watchSessions(week.start, week.end).first;
      final stats = PeriodStats.from(week, sessions);
      if (stats.completed == 0) return null;
      final prev = week.previous;
      final prevStats = PeriodStats.from(
        prev,
        await repo.watchSessions(prev.start, prev.end).first,
      );
      final tags = {
        for (final t in await ref.read(tagRepositoryProvider).watchAll().first)
          t.id: t,
      };
      final p = await ref
          .read(progressRepositoryProvider)
          .watchProgress()
          .first;
      final streak = visibleStreak(
        StreakState(
          current: p.currentStreak,
          best: p.bestStreak,
          freezes: p.streakFreezes,
          lastFocusDate: p.lastFocusDate,
        ),
        now,
      );
      return ref
          .read(fidanApiProvider)
          .coachWeekly(
            week.start,
            k.lang,
            weeklySummary(
              week: stats,
              previous: prevStats,
              sessions: sessions,
              tags: tags,
              streak: streak,
            ),
          );
    });

/// Odak koçu (belge 12): görevi böl, haftalık yorum. Pro değilse örnek.
class CoachScreen extends ConsumerWidget {
  const CoachScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.colors;
    final isPro = ref.watch(isProProvider);
    final signedIn = ref.watch(accountProvider.select((a) => a.signedIn));
    final enabled =
        ref.watch(accountAvailableProvider) &&
        ref.watch(remoteConfigProvider).coachEnabled;

    final List<Widget> body;
    if (!isPro) {
      body = const [_Sample()];
    } else if (!enabled) {
      body = [_Note(l10n.coachUnavailable)];
    } else if (!signedIn) {
      body = [
        FidanCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.coachSignIn,
                style: AppTypography.body.copyWith(color: c.textSecondary),
              ),
              const SizedBox(height: AppSpacing.l),
              const AppleSignInButton(),
            ],
          ),
        ),
      ];
    } else {
      body = const [
        _SplitCard(),
        SizedBox(height: AppSpacing.cardGap),
        _WeeklyCard(),
      ];
    }

    return Scaffold(
      backgroundColor: c.background,
      appBar: AppBar(title: Text(l10n.coachTitle)),
      body: ListView(
        padding: context.pagePadding(
          top: AppSpacing.screen,
          bottom: AppSpacing.screen,
        ),
        children: [
          ...body,
          const SizedBox(height: AppSpacing.l),
          Row(
            children: [
              Icon(
                Icons.lock_outline_rounded,
                size: 16,
                color: c.textSecondary,
              ),
              const SizedBox(width: AppSpacing.s),
              Expanded(
                child: Text(
                  l10n.coachPrivacy,
                  style: AppTypography.small.copyWith(color: c.textSecondary),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => FidanCard(
    child: Text(
      text,
      style: AppTypography.body.copyWith(color: context.colors.textSecondary),
    ),
  );
}

/// Pro olmayan kullanıcıya örnek plan ve yorum, altında "Pro'ya geç".
class _Sample extends StatelessWidget {
  const _Sample();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FidanCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.coachSample.toUpperCase(),
                style: AppTypography.small.copyWith(
                  color: c.textSecondary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: AppSpacing.s),
              Text(l10n.coachSampleTask, style: AppTypography.titleMedium),
              const SizedBox(height: AppSpacing.m),
              for (final (i, s) in [
                l10n.coachSampleStep1,
                l10n.coachSampleStep2,
                l10n.coachSampleStep3,
              ].indexed)
                _StepLine(n: i + 1, text: s),
              const SizedBox(height: AppSpacing.m),
              Divider(height: 1, color: c.line),
              const SizedBox(height: AppSpacing.m),
              Text(l10n.coachWeeklyTitle, style: AppTypography.titleMedium),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.coachSampleWeekly,
                style: AppTypography.body.copyWith(color: c.textSecondary),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.l),
        FilledButton(
          onPressed: () => showPaywall(context),
          child: Text(l10n.getPro),
        ),
      ],
    );
  }
}

class _StepLine extends StatelessWidget {
  const _StepLine({required this.n, required this.text});
  final int n;
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: c.primaryContainer,
            child: Text(
              '$n',
              style: AppTypography.small.copyWith(
                color: c.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.m),
          Expanded(
            child: Text(
              text,
              style: AppTypography.body.copyWith(color: c.text),
            ),
          ),
        ],
      ),
    );
  }
}

/// Görevi böl: görev yazılır, koç 3–6 adım önerir; adımlar düzenlenebilir,
/// ilk adım tek dokunuşla 25 dakikalık seans olarak başlar.
class _SplitCard extends ConsumerStatefulWidget {
  const _SplitCard();

  @override
  ConsumerState<_SplitCard> createState() => _SplitCardState();
}

class _SplitCardState extends ConsumerState<_SplitCard> {
  final _task = TextEditingController();
  List<TextEditingController> _steps = [];
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _task.dispose();
    for (final s in _steps) {
      s.dispose();
    }
    super.dispose();
  }

  Future<void> _split() async {
    final l10n = context.l10n;
    final task = _task.text.trim();
    if (task.length < 3) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final lang = Localizations.localeOf(context).languageCode == 'tr'
          ? 'tr'
          : 'en';
      final steps = await ref.read(fidanApiProvider).coachPlan(task, lang);
      await _save(task, steps);
      if (!mounted) return;
      setState(() {
        for (final s in _steps) {
          s.dispose();
        }
        _steps = [for (final s in steps) TextEditingController(text: s)];
      });
    } on CoachException catch (e) {
      setState(
        () => _error = switch (e.error) {
          CoachError.limit => l10n.coachLimit,
          CoachError.disabled => l10n.coachUnavailable,
          _ => l10n.coachFailed,
        },
      );
    } catch (_) {
      setState(() => _error = l10n.coachFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Plan yedeğe girer (coach_plans tablosu).
  Future<void> _save(String task, List<String> steps) async {
    final db = ref.read(appDatabaseProvider);
    final row = await db
        .into(db.coachPlans)
        .insertReturning(
          CoachPlansCompanion.insert(taskText: task, steps: jsonEncode(steps)),
        );
    await db.enqueueSync('coach_plans', row.id, 'insert');
  }

  Future<void> _startFirst() async {
    await ref
        .read(focusControllerProvider.notifier)
        .start(minutes: coachStepMinutes);
    if (mounted) context.go(AppRoutes.focus);
  }

  void _reset() => setState(() {
    for (final s in _steps) {
      s.dispose();
    }
    _steps = [];
    _task.clear();
    _error = null;
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final focusing =
        ref.watch(focusControllerProvider.select((s) => s.phase)) ==
        FocusPhase.focusing;
    return FidanCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.coachSplitTitle, style: AppTypography.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.coachSplitBody,
            style: AppTypography.small.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: AppSpacing.l),
          if (_steps.isEmpty) ...[
            TextField(
              controller: _task,
              enabled: !_busy,
              minLines: 2,
              maxLines: 4,
              maxLength: 500,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _split(),
              decoration: InputDecoration(
                labelText: l10n.coachTaskLabel,
                hintText: l10n.coachTaskHint,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: AppSpacing.s),
            FilledButton(
              onPressed: _busy ? null : _split,
              child: Text(_busy ? l10n.coachThinking : l10n.coachSplit),
            ),
          ] else ...[
            for (final (i, s) in _steps.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.s),
                child: TextField(
                  controller: s,
                  decoration: InputDecoration(
                    labelText: l10n.coachStepLabel(i + 1),
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
            const SizedBox(height: AppSpacing.s),
            FilledButton(
              onPressed: focusing ? null : _startFirst,
              child: Text(l10n.coachStartFirst),
            ),
            TextButton(onPressed: _reset, child: Text(l10n.coachNewTask)),
          ],
          if (_error != null) ...[
            const SizedBox(height: AppSpacing.s),
            Text(_error!, style: AppTypography.small.copyWith(color: c.error)),
          ],
        ],
      ),
    );
  }
}

class _WeeklyCard extends ConsumerWidget {
  const _WeeklyCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.colors;
    final key = (
      firstWeekday: firstWeekdayOf(context),
      lang: Localizations.localeOf(context).languageCode == 'tr' ? 'tr' : 'en',
    );
    final review = ref.watch(weeklyReviewProvider(key));
    final Widget content = switch (review) {
      AsyncData(value: final r?) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(r.comment, style: AppTypography.body.copyWith(color: c.text)),
          const SizedBox(height: AppSpacing.s),
          Text(
            l10n.coachWeeklyTip(r.tip),
            style: AppTypography.body.copyWith(
              color: c.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
      AsyncData() => Text(
        l10n.coachWeeklyEmpty,
        style: AppTypography.body.copyWith(color: c.textSecondary),
      ),
      AsyncError(:final error) => Text(
        error is CoachException && error.error == CoachError.limit
            ? l10n.coachLimit
            : l10n.coachFailed,
        style: AppTypography.small.copyWith(color: c.error),
      ),
      _ => const Center(child: CircularProgressIndicator()),
    };
    return FidanCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.coachWeeklyTitle, style: AppTypography.titleMedium),
          const SizedBox(height: AppSpacing.s),
          content,
        ],
      ),
    );
  }
}
