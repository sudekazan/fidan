import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/blocking/app_blocking.dart';
import '../../core/settings/settings.dart';
import '../../core/layout.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/cards.dart';
import '../../l10n/l10n.dart';
import '../pro/paywall_screen.dart';
import '../pro/pro_badge.dart';
import '../pro/pro_controller.dart';

/// Uygulama engelleme (belge 13): önce açıklama ve Ekran Süresi izni, sonra
/// mod ve iOS seçicisi. Ücretsiz en fazla 3 uygulama, Pro sınırsız.
class BlockingScreen extends ConsumerStatefulWidget {
  const BlockingScreen({super.key});

  @override
  ConsumerState<BlockingScreen> createState() => _BlockingScreenState();
}

class _BlockingScreenState extends ConsumerState<BlockingScreen> {
  bool _denied = false;

  Future<void> _allow() async {
    final ok = await ref.read(appBlockingProvider).requestAuthorization();
    if (!mounted) return;
    setState(() => _denied = !ok);
    ref.invalidate(blockingStatusProvider);
  }

  Future<void> _pick() async {
    final l10n = context.l10n;
    final blocking = ref.read(appBlockingProvider);
    final picked = await blocking.pick(
      title: l10n.blockingPickerTitle,
      cancel: l10n.cancel,
      done: l10n.doneLabel,
    );
    if (picked == null || !mounted) return;
    var keep = true;
    if (!selectionAllowed(picked, isPro: ref.read(isProProvider))) {
      keep = await _offerPro();
    }
    await blocking.commit(keep: keep);
    ref.invalidate(blockingStatusProvider);
  }

  /// Seçim ücretsiz sınırı aşıyor: Pro önerilir; alınmazsa seçim atılır.
  /// Pro satılmıyorken yalnızca sınır söylenir.
  Future<bool> _offerPro() async {
    final l10n = context.l10n;
    if (!ref.read(proVisibleProvider)) {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.blockingLimitOnlyTitle),
          content: Text(l10n.blockingLimitOnly),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.close),
            ),
          ],
        ),
      );
      return false;
    }
    final go = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.blockingLimitTitle),
        content: Text(l10n.blockingLimitBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.notNow),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.getPro),
          ),
        ],
      ),
    );
    if (go != true || !mounted) return false;
    return await showPaywall(context) == true;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final status = ref.watch(blockingStatusProvider);
    final settings = ref.watch(settingsProvider);
    final isPro = ref.watch(isProProvider);
    final proVisible = ref.watch(proVisibleProvider);

    Widget body;
    switch (status) {
      case AsyncData(:final value) when !value.authorized:
        body = FidanCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(Icons.hourglass_bottom_rounded, size: 40, color: c.primary),
              const SizedBox(height: AppSpacing.m),
              Text(
                l10n.blockingIntro,
                style: AppTypography.body.copyWith(color: c.text),
              ),
              const SizedBox(height: AppSpacing.l),
              FilledButton(onPressed: _allow, child: Text(l10n.blockingAllow)),
              if (_denied) ...[
                const SizedBox(height: AppSpacing.s),
                Text(
                  l10n.blockingDenied,
                  style: AppTypography.small.copyWith(color: c.error),
                ),
              ],
            ],
          ),
        );
      case AsyncData(:final value):
        final sel = value.selection;
        body = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FidanCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  RadioGroup<bool>(
                    groupValue: settings.blockDuringFocus,
                    onChanged: (v) => ref
                        .read(settingsProvider.notifier)
                        .update(settings.copyWith(blockDuringFocus: v)),
                    child: Column(
                      children: [
                        RadioListTile<bool>(
                          value: false,
                          title: Text(l10n.blockingModeOff),
                        ),
                        RadioListTile<bool>(
                          value: true,
                          title: Text(l10n.blockingModeFocus),
                        ),
                      ],
                    ),
                  ),
                  Divider(height: 1, color: c.line),
                  ListTile(
                    minTileHeight: AppSpacing.minTouch,
                    title: Text(l10n.blockingChoose),
                    subtitle: Text(
                      sel.isEmpty
                          ? l10n.blockingNone
                          : l10n.blockingCount(
                              sel.apps + sel.domains,
                              sel.categories,
                            ),
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: _pick,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.m),
            Text(
              l10n.blockingHowItWorks,
              style: AppTypography.small.copyWith(color: c.textSecondary),
            ),
            if (!isPro) ...[
              const SizedBox(height: AppSpacing.s),
              Row(
                children: [
                  if (proVisible) ...[
                    const ProBadge(),
                    const SizedBox(width: AppSpacing.s),
                  ],
                  Expanded(
                    child: Text(
                      proVisible
                          ? l10n.blockingFreeNote
                          : l10n.blockingLimitOnly,
                      style: AppTypography.small.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        );
      default:
        body = const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      backgroundColor: c.background,
      appBar: AppBar(title: Text(l10n.blockingTitle)),
      body: ListView(
        padding: context.pagePadding(
          top: AppSpacing.screen,
          bottom: AppSpacing.screen,
        ),
        children: [body],
      ),
    );
  }
}
