import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/api/api.dart';
import '../../../core/rules/game_rules.dart';
import '../../../core/settings/settings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_typography.dart';
import '../../../data/repositories/session_repository.dart';
import '../../../l10n/l10n.dart';
import '../../account/account_controller.dart';
import '../../account/account_widgets.dart';
import '../../pro/paywall_screen.dart';
import '../../pro/pro_controller.dart';
import '../../forest/leaf_burst.dart';
import '../../forest/tree_view.dart';
import '../../profile/names.dart';
import '../focus_controller.dart';
import '../focus_timer.dart';

/// Seans tamamlandı: kazanılan coin, seri, yeni rozet/seviye ve mola butonları.
class CompletedView extends ConsumerStatefulWidget {
  const CompletedView({super.key, required this.state});

  /// Bu ekranın gösterdiği durum. Geçişte kaybolan ekran son hâlini korur;
  /// sağlayıcıyı kendisi izlerse boşalmış seansla çizilirdi.
  final FocusState state;

  @override
  ConsumerState<CompletedView> createState() => _CompletedViewState();
}

class _CompletedViewState extends ConsumerState<CompletedView> {
  Timer? _countdown;
  int? _secondsLeft;

  @override
  void initState() {
    super.initState();
    final settings = ref.read(settingsProvider);
    if (settings.haptics) HapticFeedback.mediumImpact();
    if (settings.autoStartBreak) {
      _secondsLeft = 5;
      _countdown = Timer.periodic(const Duration(seconds: 1), (t) {
        if (!mounted) return;
        final next = _secondsLeft! - 1;
        if (next <= 0) {
          t.cancel();
          ref.read(focusControllerProvider.notifier).startBreak();
        } else {
          setState(() => _secondsLeft = next);
        }
      });
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _suggest());
  }

  /// Seans sonunda en fazla bir öneri: önce giriş, sonra Pro.
  Future<void> _suggest() async {
    if (await _suggestSignIn()) return;
    await _suggestPro();
  }

  void _holdBreak() {
    // Öneri açıkken mola kendiliğinden başlamaz.
    _countdown?.cancel();
    setState(() => _secondsLeft = null);
  }

  /// 3. tamamlanan seanstan sonra bir kez giriş önerilir (belge 10).
  Future<bool> _suggestSignIn() async {
    const key = 'account.suggested';
    final prefs = ref.read(sharedPreferencesProvider);
    if (!ref.read(accountAvailableProvider) ||
        ref.read(accountProvider).signedIn ||
        (prefs.getBool(key) ?? false)) {
      return false;
    }
    final count = await ref.read(sessionRepositoryProvider).completedCount();
    if (count < 3 || !mounted) return false;
    await prefs.setBool(key, true);
    _holdBreak();
    if (mounted) await showSignInSuggestion(context);
    return true;
  }

  /// 7 günlük seriye ulaşınca Pro bir kez önerilir (belge: Ücretsiz ve Pro).
  Future<void> _suggestPro() async {
    const key = 'pro.streakOffered';
    final prefs = ref.read(sharedPreferencesProvider);
    final streak = widget.state.result?.streak ?? 0;
    if (streak < 7 ||
        ref.read(isProProvider) ||
        !ref.read(purchasesAvailableProvider) ||
        (prefs.getBool(key) ?? false)) {
      return;
    }
    await prefs.setBool(key, true);
    if (!mounted) return;
    _holdBreak();
    await showPaywall(context);
  }

  @override
  void dispose() {
    _countdown?.cancel();
    super.dispose();
  }

  void _cancelCountdown() {
    _countdown?.cancel();
    if (_secondsLeft != null) setState(() => _secondsLeft = null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final state = widget.state;
    final ctrl = ref.read(focusControllerProvider.notifier);
    final settings = ref.watch(settingsProvider);
    final result = state.result!;
    final minutes = result.session.actualSeconds ~/ 60;
    final breakMinutes = state.isLongBreak
        ? settings.longBreakMinutes
        : settings.shortBreakMinutes;

    return Listener(
      onPointerDown: (_) => _cancelCountdown(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.screen),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: AppSpacing.xl),
            Text(
              l10n.focusMinutesDone(minutes),
              textAlign: TextAlign.center,
              style: AppTypography.body.copyWith(
                color: c.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              result.plantedTree ? l10n.completeTitle : l10n.noTreeTitle,
              textAlign: TextAlign.center,
              style: AppTypography.titleLarge.copyWith(
                fontSize: 30,
                height: 36 / 30,
              ),
            ),
            if (!result.plantedTree) ...[
              const SizedBox(height: AppSpacing.s),
              Text(
                l10n.noTreeHint,
                textAlign: TextAlign.center,
                style: AppTypography.body.copyWith(color: c.textSecondary),
              ),
            ],
            const SizedBox(height: AppSpacing.xl),
            if (result.plantedTree)
              Center(
                child: Container(
                  width: 220,
                  height: 220,
                  decoration: BoxDecoration(
                    color: c.scene,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: LeafBurst(
                    leafColor: c.primary,
                    coinColor: c.coin,
                    child: TreeView(
                      speciesId: result.session.speciesId,
                      stage: TreeStage.mature,
                      size: 170,
                    ),
                  ),
                ),
              ),
            const SizedBox(height: AppSpacing.xl),
            Row(
              children: [
                // Asıl coin çiftlikten gelir; seansın payı yoksa yazılmaz.
                if (result.coins > 0) ...[
                  Expanded(
                    child: Pop(
                      child: _StatCard(
                        icon: Icons.circle,
                        iconColor: c.coin,
                        text: l10n.coinsEarned(result.coins),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.cardGap),
                ],
                Expanded(
                  child: _StatCard(
                    icon: Icons.local_fire_department_rounded,
                    iconColor: c.breakColor,
                    text: l10n.streakDays(result.streak),
                  ),
                ),
              ],
            ),
            for (final badge in result.newBadges) ...[
              const SizedBox(height: AppSpacing.cardGap),
              _HighlightCard(
                icon: Icons.workspace_premium_rounded,
                text: l10n.newBadge(badgeName(l10n, badge)),
              ),
            ],
            if (result.newLevel != null) ...[
              const SizedBox(height: AppSpacing.cardGap),
              _HighlightCard(
                icon: Icons.trending_up_rounded,
                text: l10n.levelUp(
                  result.newLevel!,
                  levelTitleName(l10n, titleForLevel(result.newLevel!)),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.xxl),
            FilledButton(
              onPressed: () {
                _cancelCountdown();
                ctrl.startBreak();
              },
              child: Text(l10n.startBreakMinutes(breakMinutes)),
            ),
            const SizedBox(height: AppSpacing.s),
            TextButton(
              onPressed: () {
                _cancelCountdown();
                ctrl.backToIdle();
              },
              child: Text(l10n.skipBreak),
            ),
            if (_secondsLeft != null)
              Text(
                l10n.breakStartsIn(_secondsLeft!),
                textAlign: TextAlign.center,
                style: AppTypography.small.copyWith(color: c.textSecondary),
              ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.text,
  });
  final IconData icon;
  final Color iconColor;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 20),
            const SizedBox(width: AppSpacing.s),
            Expanded(
              child: Text(
                text,
                style: AppTypography.body.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Altın kart: yeni rozet ya da seviye.
class _HighlightCard extends StatelessWidget {
  const _HighlightCard({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.l),
      decoration: BoxDecoration(
        color: c.badgeBackground,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: c.badgeBorder),
      ),
      child: Row(
        children: [
          Icon(icon, color: c.coin),
          const SizedBox(width: AppSpacing.m),
          Expanded(
            child: Text(
              text,
              style: AppTypography.body.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

/// Ağaç kurudu: suçlamayan bir mesaj ve nedeni.
class WitheredView extends ConsumerWidget {
  const WitheredView({super.key, required this.state});

  /// Bu ekranın gösterdiği durum. Geçişte kaybolan ekran son hâlini korur;
  /// sağlayıcıyı kendisi izlerse boşalmış seansla çizilirdi.
  final FocusState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.colors;
    final grace = ref.watch(settingsProvider).graceSeconds;
    final reason = state.witherReason == WitherReason.leftApp
        ? (grace == 0 ? l10n.leftAppReasonNow : l10n.leftAppReason(grace))
        : null;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.screen),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSpacing.xxxl),
          Center(
            child: TreeView(
              speciesId: state.result!.session.speciesId,
              stage: TreeStage.young,
              withered: true,
              animateWither: true,
              size: 170,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            l10n.withered,
            textAlign: TextAlign.center,
            style: AppTypography.titleMedium,
          ),
          if (reason != null) ...[
            const SizedBox(height: AppSpacing.s),
            Text(
              reason,
              textAlign: TextAlign.center,
              style: AppTypography.body.copyWith(color: c.textSecondary),
            ),
          ],
          const SizedBox(height: AppSpacing.xxl),
          FilledButton(
            onPressed: ref.read(focusControllerProvider.notifier).backToIdle,
            child: Text(l10n.plantNewTree),
          ),
        ],
      ),
    );
  }
}
