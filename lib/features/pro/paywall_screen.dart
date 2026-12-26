import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/analytics.dart';
import '../../core/api/remote_config.dart';
import '../../core/audio/sounds.dart';
import '../../core/blocking/app_blocking.dart';
import '../../core/router.dart';
import '../../core/layout.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../l10n/l10n.dart';
import '../farm/farm_card.dart';
import '../farm/farm_samples.dart';
import '../forest/tree_view.dart';
import '../timer/focus_timer.dart';
import 'pro_controller.dart';
import 'purchases.dart';

/// Pro ekranını açar (tam ekran, alttan). Kullanıcı Pro olduysa true döner.
Future<bool> showPaywall(BuildContext context) async =>
    await context.push<bool>(AppRoutes.pro) ?? false;

/// Mağaza fiyatlarını yükler; boşsa satın alma şu an yok demektir.
final proPlansProvider = FutureProvider.autoDispose<List<ProPlan>>((ref) async {
  final gateway = ref.watch(purchaseGatewayProvider);
  if (!gateway.available) return const [];
  await gateway.configure();
  return gateway.plans();
});

/// Pro ekranı (belge 11 ve EK D.6): çalışan avantajlar, 3 plan, deneme butonu,
/// geri yükleme ve zorunlu bağlantılar. Kapatma (X) her zaman görünür.
class PaywallScreen extends ConsumerStatefulWidget {
  const PaywallScreen({super.key});

  @override
  ConsumerState<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends ConsumerState<PaywallScreen> {
  PlanKind _selected = PlanKind.annual;
  bool _busy = false;
  bool _thanks = false;

  @override
  void initState() {
    super.initState();
    Analytics.send(Signal.paywallShown);
  }

  void _snack(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _buy(ProPlan plan) async {
    setState(() => _busy = true);
    final outcome = await ref.read(proProvider.notifier).buy(plan);
    if (!mounted) return;
    setState(() => _busy = false);
    switch (outcome) {
      case PurchaseOutcome.success:
        Analytics.send(Signal.purchased, {'plan': plan.kind.name});
        setState(() => _thanks = true);
      case PurchaseOutcome.canceled:
        break;
      case PurchaseOutcome.failed:
        _snack(context.l10n.purchaseFailed);
    }
  }

  /// Pro ağaçları da dikilmiş örnek çiftlik.
  final _sample = sampleFarm(FarmSample.full);

  Future<void> _restore() async {
    final l10n = context.l10n;
    setState(() => _busy = true);
    final r = await ref.read(proProvider.notifier).restore();
    if (!mounted) return;
    setState(() => _busy = false);
    if (r == true) {
      _snack(l10n.restoreDone);
      context.pop(true);
    } else {
      _snack(r == null ? l10n.restoreFailed : l10n.restoreNone);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final plans = ref.watch(proPlansProvider);
    final config = ref.watch(remoteConfigProvider);
    final sounds =
        ref.watch(soundLibraryProvider).value?.ambientSounds ?? const [];

    return Scaffold(
      backgroundColor: c.background,
      body: SafeArea(
        child: Stack(
          children: [
            if (_thanks)
              const _Thanks()
            else
              ListView(
                padding: context.pagePadding(
                  top: AppSpacing.s + 44 + AppSpacing.m,
                  bottom: AppSpacing.xl,
                  fullScreen: true,
                ),
                children: [
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: SizedBox(
                        height: 190,
                        child: FarmCard(farm: _sample),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.m),
                  Text(
                    l10n.proTitle,
                    style: AppTypography.display,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    l10n.proSubtitle,
                    style: AppTypography.body.copyWith(color: c.textSecondary),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  // Yalnızca bu sürümde gerçekten çalışanlar yazar.
                  _Benefit(Icons.park_outlined, l10n.proBenefitTrees),
                  _Benefit(Icons.insights_rounded, l10n.proBenefitStats),
                  if (ref.watch(coachAvailableProvider))
                    _Benefit(Icons.psychology_outlined, l10n.proBenefitCoach),
                  if (ref.watch(blockingAvailableProvider))
                    _Benefit(Icons.block_rounded, l10n.proBenefitBlocking),
                  if (sounds.any((s) => s.pro))
                    _Benefit(
                      Icons.music_note_rounded,
                      l10n.proBenefitSounds(sounds.length),
                    ),
                  const SizedBox(height: AppSpacing.l),
                  ...switch (plans) {
                    AsyncData(:final value) when value.isNotEmpty => _plans(
                      value,
                    ),
                    AsyncLoading() => [
                      const Padding(
                        padding: EdgeInsets.all(AppSpacing.xl),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                    ],
                    _ => [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.l,
                        ),
                        child: Text(
                          l10n.purchasesUnavailable,
                          style: AppTypography.body.copyWith(
                            color: c.textSecondary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  },
                  const SizedBox(height: AppSpacing.m),
                  Wrap(
                    alignment: WrapAlignment.center,
                    children: [
                      TextButton(
                        onPressed: _busy ? null : _restore,
                        child: Text(l10n.restorePurchases),
                      ),
                      if (config.termsUrl != null)
                        TextButton(
                          onPressed: () => _open(config.termsUrl!),
                          child: Text(l10n.termsOfUse),
                        ),
                      if (config.privacyUrl != null)
                        TextButton(
                          onPressed: () => _open(config.privacyUrl!),
                          child: Text(l10n.privacyPolicy),
                        ),
                    ],
                  ),
                ],
              ),
            Positioned(
              top: AppSpacing.s,
              right: AppSpacing.s,
              child: IconButton.filledTonal(
                style: IconButton.styleFrom(
                  minimumSize: const Size(44, 44),
                  backgroundColor: c.surface,
                  foregroundColor: c.text,
                ),
                tooltip: l10n.close,
                onPressed: () => context.pop(_thanks),
                icon: const Icon(Icons.close_rounded),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _open(String url) =>
      launchUrl(Uri.parse(url), mode: LaunchMode.inAppBrowserView);

  List<Widget> _plans(List<ProPlan> plans) {
    final l10n = context.l10n;
    final c = context.colors;
    final locale = Localizations.localeOf(context).toLanguageTag();
    ProPlan? of(PlanKind k) => plans.where((p) => p.kind == k).firstOrNull;
    final annual = of(PlanKind.annual);
    final monthly = of(PlanKind.monthly);
    final selected = of(_selected) ?? plans.first;

    String money(ProPlan p, double v) => NumberFormat.simpleCurrency(
      locale: locale,
      name: p.currencyCode,
    ).format(v);
    int? save;
    if (annual != null && monthly != null && monthly.priceValue > 0) {
      save = ((1 - annual.priceValue / (monthly.priceValue * 12)) * 100)
          .round();
      if (save <= 0) save = null;
    }

    String detail(ProPlan p) => switch (p.kind) {
      PlanKind.annual => [
        l10n.planPerMonth(money(p, p.priceValue / 12)),
        if (p.trialDays != null) l10n.planTrial(p.trialDays!),
      ].join(' · '),
      PlanKind.monthly => '',
      PlanKind.lifetime => l10n.planOneTime,
    };

    final trial = selected.kind == PlanKind.annual ? selected.trialDays : null;
    final now = ref.read(clockProvider)();
    final terms = switch (selected.kind) {
      PlanKind.annual when trial != null => l10n.trialTerms(
        DateFormat.yMMMd(locale).format(now.add(Duration(days: trial))),
        selected.price,
      ),
      PlanKind.annual => l10n.yearlyTerms(selected.price),
      PlanKind.monthly => l10n.monthlyTerms(selected.price),
      PlanKind.lifetime => l10n.lifetimeTerms(selected.price),
    };

    return [
      for (final p in plans)
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.s),
          child: _PlanCard(
            title: switch (p.kind) {
              PlanKind.annual => l10n.planYearly,
              PlanKind.monthly => l10n.planMonthly,
              PlanKind.lifetime => l10n.planLifetime,
            },
            price: p.price,
            detail: detail(p),
            tag: p.kind == PlanKind.annual && save != null
                ? l10n.planSave(save)
                : null,
            selected: p.kind == selected.kind,
            onTap: () => setState(() => _selected = p.kind),
          ),
        ),
      const SizedBox(height: AppSpacing.m),
      FilledButton(
        onPressed: _busy ? null : () => _buy(selected),
        child: _busy
            ? SizedBox.square(
                dimension: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: c.onPrimary,
                ),
              )
            : Text(switch (selected.kind) {
                PlanKind.annual when trial != null => l10n.startTrial(trial),
                PlanKind.lifetime => l10n.buyLifetime,
                _ => l10n.subscribeNow,
              }),
      ),
      const SizedBox(height: AppSpacing.s),
      Text(
        terms,
        style: AppTypography.small.copyWith(color: c.textSecondary),
        textAlign: TextAlign.center,
      ),
    ];
  }
}

class _Benefit extends StatelessWidget {
  const _Benefit(this.icon, this.label);
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: c.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: c.primary, size: 22),
          ),
          const SizedBox(width: AppSpacing.m),
          Expanded(
            child: Text(
              label,
              style: AppTypography.body.copyWith(
                color: c.text,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.title,
    required this.price,
    required this.detail,
    required this.selected,
    required this.onTap,
    this.tag,
  });

  final String title;
  final String price;
  final String detail;
  final String? tag;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.button),
          side: BorderSide(
            color: selected ? c.primary : c.line,
            width: selected ? 2 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.button),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.l),
            child: Row(
              children: [
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  color: selected ? c.primary : c.textSecondary,
                ),
                const SizedBox(width: AppSpacing.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              title,
                              style: AppTypography.body.copyWith(
                                color: c.text,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          if (tag != null) ...[
                            const SizedBox(width: AppSpacing.s),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: c.badgeBackground,
                                border: Border.all(color: c.badgeBorder),
                                borderRadius: BorderRadius.circular(
                                  AppRadius.chip,
                                ),
                              ),
                              child: Text(
                                tag!,
                                style: AppTypography.small.copyWith(
                                  color: c.text,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (detail.isNotEmpty)
                        Text(
                          detail,
                          style: AppTypography.small.copyWith(
                            color: c.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
                Text(
                  price,
                  style: AppTypography.body.copyWith(
                    color: c.text,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Thanks extends StatelessWidget {
  const _Thanks();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.screen),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(
            child: TreeView(
              speciesId: 'akcaagac',
              stage: TreeStage.mature,
              size: 160,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            l10n.proThanksTitle,
            style: AppTypography.display,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.s),
          Text(
            l10n.proThanksBody,
            style: AppTypography.body.copyWith(color: c.textSecondary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xxl),
          FilledButton(
            onPressed: () => context.pop(true),
            child: Text(l10n.proThanksButton),
          ),
        ],
      ),
    );
  }
}
