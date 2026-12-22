import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/audio/sounds.dart';
import '../../../core/settings/settings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/sheet.dart';
import '../../../l10n/l10n.dart';
import '../../pro/paywall_screen.dart';
import '../../pro/pro_badge.dart';
import '../../pro/pro_controller.dart';

String ambientName(AppLocalizations l10n, AmbientSound s) => switch (s) {
  AmbientSound.rain => l10n.soundRain,
  AmbientSound.forest => l10n.soundForest,
  AmbientSound.cafe => l10n.soundCafe,
  AmbientSound.waves => l10n.soundWaves,
  AmbientSound.fireplace => l10n.soundFireplace,
  AmbientSound.wind => l10n.soundWind,
  AmbientSound.brownNoise => l10n.soundBrownNoise,
  AmbientSound.nightInsects => l10n.soundNightInsects,
};

String completionName(AppLocalizations l10n, int index) => switch (index) {
  1 => l10n.soundBird,
  2 => l10n.soundGong,
  _ => l10n.soundChimes,
};

/// Şu an çalan arka plan sesi (dosyası var ve erişim izni var); yoksa null.
final activeAmbientProvider = Provider<AmbientSound?>((ref) {
  final s = AmbientSound.byId(ref.watch(settingsProvider).ambientSound);
  final lib = ref.watch(soundLibraryProvider).value ?? SoundLibrary.empty;
  if (s == null || lib.ambient(s) == null) return null;
  if (s.pro && !ref.watch(isProProvider)) return null;
  return s;
});

/// Arka plan sesi seçimi. Pro sesine dokunan Pro değilse Pro ekranı açılır.
Future<void> showSoundSheet(BuildContext context, WidgetRef ref) async {
  final picked = await showFidanSheet<(AmbientSound?,)>(context, (context) {
    return Consumer(
      builder: (context, ref, _) {
        final l10n = context.l10n;
        final c = context.colors;
        final lib = ref.watch(soundLibraryProvider).value ?? SoundLibrary.empty;
        final isPro = ref.watch(isProProvider);
        final current = ref.watch(activeAmbientProvider);
        Widget tile(AmbientSound? s) {
          final selected = s == current;
          return ListTile(
            contentPadding: EdgeInsets.zero,
            minTileHeight: AppSpacing.minTouch,
            title: Row(
              children: [
                Flexible(
                  child: Text(s == null ? l10n.soundOff : ambientName(l10n, s)),
                ),
                if (s != null && s.pro && !isPro) ...[
                  const SizedBox(width: AppSpacing.s),
                  const ProBadge(),
                ],
              ],
            ),
            selected: selected,
            trailing: selected
                ? Icon(Icons.check_rounded, color: c.primary)
                : null,
            onTap: () => Navigator.pop(context, (s,)),
          );
        }

        return SheetBody(
          title: l10n.backgroundSound,
          child: Column(
            children: [tile(null), for (final s in lib.ambientSounds) tile(s)],
          ),
        );
      },
    );
  });
  if (picked == null || !context.mounted) return;
  final s = picked.$1;
  if (s != null && s.pro && !ref.read(isProProvider)) {
    final bought = await showPaywall(context);
    if (bought != true) return;
  }
  final settings = ref.read(settingsProvider);
  await ref
      .read(settingsProvider.notifier)
      .update(settings.copyWith(ambientSound: () => s?.id));
}
