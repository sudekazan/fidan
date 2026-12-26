import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/api/api.dart';
import '../../../core/rules/farm_rules.dart';
import '../../../core/rules/game_rules.dart';
import '../../../core/settings/settings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_typography.dart';
import '../../../data/repositories/farm_repository.dart';
import '../../../data/repositories/session_repository.dart';
import '../../../l10n/l10n.dart';
import '../../account/account_controller.dart';
import '../../account/account_widgets.dart';
import '../../farm/farm_model.dart';
import '../../farm/farm_outlook.dart';
import '../../farm/farm_thing_view.dart';
import '../../farm/farm_work.dart';
import '../../farm/product_row.dart';
import '../../pro/paywall_screen.dart';
import '../../pro/pro_controller.dart';
import '../../forest/leaf_burst.dart';
import '../../profile/names.dart';
import '../focus_controller.dart';

/// Seans tamamlandı: toplanacak ve yoldaki ürünler, seri, yeni rozet/seviye.
/// Altta tek ana düğme durur: önce toplar, sonra molayı başlatır.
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

  /// Seans sonundaki çiftlik; toplayınca yenilenir.
  late FarmState? _farm = widget.state.result?.farm;

  /// "Hepsini topla" ile kazanılan coin.
  int? _collected;

  /// Toplama sürerken ve hemen sonrasında açık. Aynı düğme molaya dönüştüğü
  /// için çift dokunuş molayı başlatmasın.
  var _collecting = false;
  Timer? _settle;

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
          unawaited(_autoBreak());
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
    _settle?.cancel();
    super.dispose();
  }

  void _cancelCountdown() {
    _countdown?.cancel();
    if (_secondsLeft != null) setState(() => _secondsLeft = null);
  }

  /// Mola kendiliğinden başlarken ürünler de toplanır.
  Future<void> _autoBreak() async {
    if (_farm?.hasReady ?? false) await _collect();
    if (!mounted) return;
    // Bu arada elle geçildiyse mola ikinci kez başlamasın.
    if (ref.read(focusControllerProvider).phase == FocusPhase.completed) {
      await ref.read(focusControllerProvider.notifier).startBreak();
    }
  }

  void _startBreak() {
    if (_collecting) return;
    _cancelCountdown();
    ref.read(focusControllerProvider.notifier).startBreak();
  }

  Future<void> _collect() async {
    if (_collecting) return;
    _collecting = true;
    final isPro = ref.read(isProProvider);
    var earned = 0;
    final farm = await ref.read(farmRepositoryProvider).change((farm) {
      final after = farm.gatherAll(isPro: isPro);
      earned = after.coins - farm.coins;
      return after;
    });
    if (ref.read(settingsProvider).haptics) {
      unawaited(HapticFeedback.mediumImpact());
    }
    if (!mounted) return;
    setState(() {
      _farm = farm;
      _collected = (_collected ?? 0) + earned;
    });
    _settle = Timer(
      const Duration(milliseconds: 500),
      () => _collecting = false,
    );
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
    final isPro = ref.watch(isProProvider);
    // Çiftlik sekmesinde toplanırsa buradaki liste de yenilenir.
    ref.listen(farmProvider, (_, next) {
      if (next.value case final farm? when _farm != null) {
        setState(() => _farm = farm);
      }
    });
    final products = _farm?.outlook ?? const <ProductOutlook>[];
    final ready = [
      for (final o in products)
        if (o.ready > 0) o,
    ];
    final growing = [
      for (final o in products)
        if (o.ready == 0 && o.nearest != null) o,
    ]..sort((a, b) => a.minutesLeft.compareTo(b.minutesLeft));
    final harvest = ready.isNotEmpty || _collected != null;

    return Listener(
      onPointerDown: (_) => _cancelCountdown(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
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
                    !result.plantedTree
                        ? l10n.noTreeTitle
                        : harvest
                        ? l10n.resultHarvest
                        : l10n.resultGrew,
                    textAlign: TextAlign.center,
                    style: AppTypography.titleLarge.copyWith(
                      fontSize: 30,
                      height: 36 / 30,
                    ),
                  ),
                  if (!result.plantedTree) ...[
                    const SizedBox(height: AppSpacing.s),
                    Text(
                      l10n.resultTooShort,
                      textAlign: TextAlign.center,
                      style: AppTypography.body.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xl),
                  if (result.plantedTree)
                    Center(
                      child: Container(
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                          color: c.scene,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: LeafBurst(
                          leafColor: c.primary,
                          coinColor: c.coin,
                          child: SizedBox.square(
                            dimension: 92,
                            child: switch (ready.firstOrNull) {
                              final o? => FarmIcon(o.product.icon),
                              null => const FarmOfferView(
                                kind: OfferKind.field,
                              ),
                            },
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: AppSpacing.xl),
                  if (ready.isNotEmpty) ...[
                    ProductCard(
                      title: l10n.resultCollect,
                      rows: [
                        for (final o in ready)
                          ProductRow(
                            o,
                            key: ValueKey(o.product),
                            ready: l10n.coinsEarned(o.coins(isPro: isPro)),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.cardGap),
                  ],
                  if (_collected case final coins?) ...[
                    Pop(
                      child: _HighlightCard(
                        icon: Icons.check_circle_rounded,
                        text: l10n.resultCollected(coins),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.cardGap),
                  ],
                  if (result.gift) ...[
                    Pop(
                      child: _HighlightCard(
                        leading: const SizedBox.square(
                          dimension: 56,
                          child: FarmThingView(
                            thing: FarmThing.tree,
                            species: giftTree,
                          ),
                        ),
                        text: l10n.resultGift,
                        detail: l10n.resultGiftBody(treeProduce.minutes),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.cardGap),
                  ],
                  if (growing.isNotEmpty) ...[
                    ProductCard(
                      title: l10n.resultOnTheWay,
                      rows: [
                        for (final o in growing)
                          ProductRow(o, key: ValueKey(o.product), ready: ''),
                      ],
                      footer: Text(
                        l10n.resultKept,
                        style: AppTypography.small.copyWith(
                          color: c.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.cardGap),
                  ],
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
                      // Henüz serisi yoksa "0 günlük seri" yazmaz.
                      if (result.streak > 0)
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
                ],
              ),
            ),
          ),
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
                  onPressed: ready.isEmpty ? _startBreak : _collect,
                  child: Text(
                    ready.isEmpty
                        ? l10n.startBreakMinutes(breakMinutes)
                        : l10n.farmCollectAll,
                  ),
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
        ],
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

/// Altın kart: hediye, yeni rozet ya da seviye.
class _HighlightCard extends StatelessWidget {
  const _HighlightCard({
    this.icon,
    this.leading,
    required this.text,
    this.detail,
  });
  final IconData? icon;

  /// Simge yerine resim.
  final Widget? leading;
  final String text;
  final String? detail;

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
          leading ?? Icon(icon, color: c.coin),
          const SizedBox(width: AppSpacing.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  text,
                  style: AppTypography.body.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (detail case final d?)
                  Text(
                    d,
                    style: AppTypography.small.copyWith(color: c.textSecondary),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Vazgeçilen seans: suçlamayan bir mesaj. Çiftliğe bir şey olmaz.
class WitheredView extends ConsumerWidget {
  const WitheredView({super.key, required this.state});

  /// Bu ekranın gösterdiği durum. Geçişte kaybolan ekran son hâlini korur;
  /// sağlayıcıyı kendisi izlerse boşalmış seansla çizilirdi.
  final FocusState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.screen),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSpacing.xxxl),
          const Center(
            child: SizedBox.square(
              dimension: 170,
              child: FarmOfferView(kind: OfferKind.field),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            l10n.focusMissed,
            textAlign: TextAlign.center,
            style: AppTypography.titleMedium,
          ),
          const SizedBox(height: AppSpacing.xxl),
          FilledButton(
            onPressed: ref.read(focusControllerProvider.notifier).backToIdle,
            child: Text(l10n.focusTryAgain),
          ),
        ],
      ),
    );
  }
}
