import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/layout.dart';
import '../../core/theme/app_theme.dart';
import '../../core/blocking/app_blocking.dart';
import '../../core/api/remote_config.dart';
import '../../core/notifications/reminder_plan.dart';
import '../../core/settings/settings.dart';
import '../../data/repositories/tag_repository.dart';
import '../account/account_controller.dart';
import '../pro/pro_controller.dart';
import '../../l10n/l10n.dart';
import '../farm/farm_pane.dart';
import 'focus_controller.dart';
import 'views/active_view.dart';
import 'views/break_view.dart';
import 'views/idle_view.dart';
import 'views/result_views.dart';

/// Odak sekmesi: durumuna göre boşta, aktif seans, tamamlandı, kurudu ya da mola.
class FocusScreen extends ConsumerStatefulWidget {
  const FocusScreen({super.key});

  @override
  ConsumerState<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends ConsumerState<FocusScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
  }

  /// İlk açılışta başlangıç etiketlerini ekler, yarım kalan seansı geri yükler.
  Future<void> _bootstrap() async {
    final l10n = context.l10n;
    final c = context.colors;
    final firstTag = await ref.read(tagRepositoryProvider).ensureDefaults([
      l10n.tagStudy,
      l10n.tagWork,
      l10n.tagReading,
    ]);
    final settings = ref.read(settingsProvider);
    if (firstTag != null && settings.tagId == null) {
      await ref
          .read(settingsProvider.notifier)
          .update(settings.copyWith(tagId: () => firstTag));
    }
    // Engel ekranının metni ve renkleri (eklenti App Group'tan okur).
    unawaited(
      ref.read(appBlockingProvider).setShieldLook((
        title: l10n.shieldText,
        subtitle: '',
        button: l10n.close,
        background: c.background.toARGB32(),
        text: c.text.toARGB32(),
        accent: c.primary.toARGB32(),
      )),
    );
    await ref.read(focusControllerProvider.notifier).restore();
    await ref.read(reminderServiceProvider).refresh();
    // Abonelik ve uzaktan ayarlar ağdan gelir; seansı beklemeden yenilenir.
    unawaited(ref.read(proProvider.notifier).refresh());
    unawaited(ref.read(remoteConfigProvider.notifier).refresh());
    // Açılışta bekleyen değişiklikleri gönder, diğer cihazdakileri al.
    await ref.read(accountProvider.notifier).backupQuietly();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(focusControllerProvider);
    // iPad'de zamanlayıcının yanında (dikeyde altında) canlı çiftlik durur.
    final wide = context.sideBySide, tablet = context.isTablet;
    Widget safe(Widget view) => KeyedSubtree(
      key: ValueKey(state.phase.name),
      child: !tablet
          ? SafeArea(child: view)
          : Flex(
              direction: wide ? Axis.horizontal : Axis.vertical,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (wide)
                  SizedBox(
                    width: timerColumnWidth,
                    child: SafeArea(right: false, child: view),
                  )
                else
                  Expanded(
                    flex: 2,
                    child: ColoredBox(
                      color: state.phase == FocusPhase.onBreak
                          ? context.colors.breakBackground
                          : context.colors.background,
                      child: SafeArea(
                        bottom: false,
                        child: Center(child: SizedBox(width: 560, child: view)),
                      ),
                    ),
                  ),
                const Expanded(child: FarmPane()),
              ],
            ),
    );
    final child = switch (state.phase) {
      FocusPhase.idle => safe(const IdleView()),
      // Çiftlik ekranın kenarlarına kadar uzanır.
      FocusPhase.focusing => ActiveView(
        key: ValueKey(state.phase.name),
        state: state,
      ),
      FocusPhase.completed => safe(CompletedView(state: state)),
      FocusPhase.withered => safe(WitheredView(state: state)),
      FocusPhase.onBreak => safe(BreakView(state: state)),
    };
    return Scaffold(
      body: AnimatedSwitcher(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 250),
        // Kaybolmakta olan ekranın düğmeleri dokunuş almaz.
        layoutBuilder: (current, previous) => Stack(
          alignment: Alignment.center,
          children: [
            for (final w in [...previous, ?current])
              IgnorePointer(
                key: w.key,
                ignoring: !identical(w, current),
                child: w,
              ),
          ],
        ),
        child: child,
      ),
    );
  }
}
