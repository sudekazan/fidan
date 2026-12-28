import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/api/api.dart';
import '../../core/api/remote_config.dart';
import '../../core/audio/sounds.dart';
import '../../core/blocking/app_blocking.dart';
import '../../core/format.dart';
import '../../core/notifications/notifications.dart';
import '../../core/notifications/reminder_plan.dart';
import '../../core/router.dart';
import '../../core/rules/game_rules.dart';
import '../../core/settings/settings.dart';
import '../../core/layout.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/cards.dart';
import '../../core/widgets/sheet.dart';
import '../../core/widgets/wheel_sheet.dart';
import '../../data/database/app_database.dart';
import '../../data/repositories/progress_repository.dart';
import '../../l10n/l10n.dart';
import '../account/account_controller.dart';
import '../timer/sheets/sound_sheet.dart';
import 'reset_data.dart';

/// Ayarlar (belge 9, EK D 7). Bitiş sesi, çiftlik sesleri, ekranı açık tut
/// ve uygulama engelleme satırları, özellikleri hazır olunca eklenir.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.colors;
    final s = ref.watch(settingsProvider);
    final sounds = ref.watch(soundLibraryProvider).value ?? SoundLibrary.empty;
    final ctrl = ref.read(settingsProvider.notifier);
    final legal = ref.watch(remoteConfigProvider);
    final goal =
        ref.watch(progressProvider).value?.dailyGoalMinutes ?? defaultDailyGoal;

    Future<void> set(AppSettings next) => ctrl.update(next);

    Future<void> setReminders(AppSettings next) async {
      await ctrl.update(next);
      await ref.read(reminderServiceProvider).refresh();
    }

    Future<void> pick(
      String title,
      List<int> values,
      int current,
      String Function(int) label,
      AppSettings Function(int) apply,
    ) async {
      final v = await pickFromWheel(
        context,
        title: title,
        values: values,
        current: current,
        label: label,
      );
      if (v != null) await set(apply(v));
    }

    Future<int?> pickTime(int? current) async {
      final m = current ?? 0;
      final t = await showTimePicker(
        context: context,
        initialTime: TimeOfDay(hour: m ~/ 60, minute: m % 60),
      );
      return t == null ? null : t.hour * 60 + t.minute;
    }

    return Scaffold(
      backgroundColor: c.background,
      appBar: AppBar(title: Text(l10n.settings)),
      body: ListView(
        padding: context.pagePadding(top: AppSpacing.s, bottom: AppSpacing.xxl),
        children: [
          _Group(
            title: l10n.settingsTimer,
            children: [
              _ValueRow(
                label: l10n.settingFocus,
                value: l10n.minutes(s.focusMinutes),
                onTap: () => pick(
                  l10n.settingFocus,
                  [for (var m = 5; m <= 120; m += 5) m],
                  s.focusMinutes,
                  l10n.minutes,
                  (v) => s.copyWith(focusMinutes: v),
                ),
              ),
              _ValueRow(
                label: l10n.settingDailyGoal,
                value: formatMinutes(l10n, goal),
                onTap: () async {
                  final v = await pickFromWheel(
                    context,
                    title: l10n.settingDailyGoal,
                    values: [for (var m = 15; m <= 480; m += 15) m],
                    current: goal,
                    label: (m) => formatMinutes(l10n, m),
                  );
                  if (v != null) {
                    await ref.read(progressRepositoryProvider).setDailyGoal(v);
                  }
                },
              ),
              _ValueRow(
                label: l10n.settingShortBreak,
                value: l10n.minutes(s.shortBreakMinutes),
                onTap: () => pick(
                  l10n.settingShortBreak,
                  [for (var m = 1; m <= 30; m++) m],
                  s.shortBreakMinutes,
                  l10n.minutes,
                  (v) => s.copyWith(shortBreakMinutes: v),
                ),
              ),
              _ValueRow(
                label: l10n.settingLongBreak,
                value: l10n.minutes(s.longBreakMinutes),
                onTap: () => pick(
                  l10n.settingLongBreak,
                  [for (var m = 5; m <= 60; m += 5) m],
                  s.longBreakMinutes,
                  l10n.minutes,
                  (v) => s.copyWith(longBreakMinutes: v),
                ),
              ),
              _ValueRow(
                label: l10n.settingLongBreakEvery,
                value: l10n.focusesCount(s.longBreakEvery),
                onTap: () => pick(
                  l10n.settingLongBreakEvery,
                  [for (var n = 2; n <= 8; n++) n],
                  s.longBreakEvery,
                  l10n.focusesCount,
                  (v) => s.copyWith(longBreakEvery: v),
                ),
              ),
              _SwitchRow(
                label: l10n.settingAutoBreak,
                value: s.autoStartBreak,
                onChanged: (v) => set(s.copyWith(autoStartBreak: v)),
              ),
              _SwitchRow(
                label: l10n.settingAutoFocus,
                value: s.autoStartFocus,
                onChanged: (v) => set(s.copyWith(autoStartFocus: v)),
              ),
            ],
          ),
          if (ref.watch(blockingAvailableProvider))
            _Group(
              title: l10n.settingsFocusRules,
              children: [
                _ValueRow(
                  label: l10n.blockingTitle,
                  value: s.blockDuringFocus
                      ? l10n.blockingModeFocus
                      : l10n.blockingModeOff,
                  onTap: () => context.go(AppRoutes.blocking),
                ),
              ],
            ),
          _Group(
            title: l10n.settingsSoundHaptics,
            children: [
              if (sounds.completionSounds.isNotEmpty)
                _ValueRow(
                  label: l10n.settingCompletionSound,
                  value: completionName(l10n, s.completionSound),
                  onTap: () async {
                    final v = await _pickOption<int>(
                      context,
                      l10n.settingCompletionSound,
                      [
                        for (final i in sounds.completionSounds)
                          (i, completionName(l10n, i)),
                      ],
                      s.completionSound,
                    );
                    if (v == null) return;
                    await set(s.copyWith(completionSound: v.$1));
                    final path = sounds.completion(v.$1);
                    if (path != null) {
                      await ref.read(soundPlayerProvider).once(path);
                    }
                  },
                ),
              if (sounds.forestBirds != null)
                _SwitchRow(
                  label: l10n.settingForestSounds,
                  value: s.forestSounds,
                  onChanged: (v) => set(s.copyWith(forestSounds: v)),
                ),
              _SwitchRow(
                label: l10n.settingHaptics,
                value: s.haptics,
                onChanged: (v) => set(s.copyWith(haptics: v)),
              ),
            ],
          ),
          _Group(
            title: l10n.settingsNotifications,
            children: [
              _SwitchRow(
                label: l10n.settingDailyReminder,
                value: s.dailyReminder,
                onChanged: (on) async {
                  if (!on) {
                    await setReminders(s.copyWith(dailyReminder: false));
                    return;
                  }
                  // Saat seçilmeden açılmaz; varsayılan saat yok.
                  final minutes =
                      s.dailyReminderMinutes ??
                      await pickTime(s.dailyReminderMinutes);
                  if (minutes == null) return;
                  await LocalFocusNotifications.requestPermission();
                  await setReminders(
                    s.copyWith(
                      dailyReminder: true,
                      dailyReminderMinutes: () => minutes,
                    ),
                  );
                },
              ),
              if (s.dailyReminder && s.dailyReminderMinutes != null)
                _ValueRow(
                  label: l10n.settingReminderTime,
                  value: _formatTime(context, s.dailyReminderMinutes!),
                  onTap: () async {
                    final m = await pickTime(s.dailyReminderMinutes);
                    if (m != null) {
                      await setReminders(
                        s.copyWith(dailyReminderMinutes: () => m),
                      );
                    }
                  },
                ),
              _SwitchRow(
                label: l10n.settingStreakReminder,
                hint: l10n.settingStreakReminderHint,
                value: s.streakReminder,
                onChanged: (v) => setReminders(s.copyWith(streakReminder: v)),
              ),
            ],
          ),
          _Group(
            title: l10n.settingsAppearance,
            children: [
              _ValueRow(
                label: l10n.settingTheme,
                value: _themeName(l10n, s.themeMode),
                onTap: () async {
                  final v = await _pickOption<ThemeMode>(
                    context,
                    l10n.settingTheme,
                    [
                      for (final m in [
                        ThemeMode.system,
                        ThemeMode.light,
                        ThemeMode.dark,
                      ])
                        (m, _themeName(l10n, m)),
                    ],
                    s.themeMode,
                  );
                  if (v != null) await set(s.copyWith(themeMode: v.$1));
                },
              ),
              _ValueRow(
                label: l10n.settingLanguage,
                value: _languageName(l10n, s.localeCode),
                onTap: () async {
                  final v = await _pickOption<String?>(
                    context,
                    l10n.settingLanguage,
                    [
                      for (final code in [null, 'en', 'tr'])
                        (code, _languageName(l10n, code)),
                    ],
                    s.localeCode,
                  );
                  if (v != null) {
                    await setReminders(s.copyWith(localeCode: () => v.$1));
                  }
                },
              ),
            ],
          ),
          if (ref.watch(accountAvailableProvider))
            _Group(
              title: l10n.account,
              children: [
                _ValueRow(
                  label: ref.watch(accountProvider).signedIn
                      ? (ref.watch(accountProvider).name ?? l10n.appleAccount)
                      : l10n.signInWithApple,
                  onTap: () => context.go(AppRoutes.account),
                ),
              ],
            ),
          _Group(
            title: l10n.settingsData,
            children: [
              _ValueRow(
                label: l10n.exportData,
                onTap: () => _export(context, ref),
              ),
              _ValueRow(
                label: l10n.deleteAllData,
                danger: true,
                onTap: () => _confirmDeleteAll(context, ref),
              ),
            ],
          ),
          // Apple, politikaya uygulama içinden ulaşılmasını ister.
          if (legal.privacyUrl != null || legal.termsUrl != null)
            _Group(
              title: l10n.settingsLegal,
              children: [
                if (legal.privacyUrl case final url?)
                  _ValueRow(
                    label: l10n.privacyPolicy,
                    onTap: () => _openUrl(url),
                  ),
                if (legal.termsUrl case final url?)
                  _ValueRow(label: l10n.termsOfUse, onTap: () => _openUrl(url)),
              ],
            ),
          // Harita denemesi mağaza sürümünde görünmez.
          if (!kReleaseMode)
            _Group(
              title: l10n.farmPreviewGroup,
              children: [
                _ValueRow(
                  label: l10n.farmPreview,
                  onTap: () => context.push(AppRoutes.farmPreview),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

Future<void> _openUrl(String url) =>
    launchUrl(Uri.parse(url), mode: LaunchMode.inAppBrowserView);

String _formatTime(BuildContext context, int minutes) =>
    MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );

String _themeName(AppLocalizations l10n, ThemeMode m) => switch (m) {
  ThemeMode.system => l10n.themeSystem,
  ThemeMode.light => l10n.themeLight,
  ThemeMode.dark => l10n.themeDark,
};

String _languageName(AppLocalizations l10n, String? code) => switch (code) {
  'en' => l10n.languageEnglish,
  'tr' => l10n.languageTurkish,
  _ => l10n.languageSystem,
};

/// Seçenek listesi alt sayfası. Seçilen değeri kayıt (record) içinde döner;
/// böylece "boş" (sistem dili) de seçilebilir.
Future<(T,)?> _pickOption<T>(
  BuildContext context,
  String title,
  List<(T, String)> options,
  T current,
) {
  return showFidanSheet<(T,)>(context, (context) {
    final c = context.colors;
    return SheetBody(
      title: title,
      child: Column(
        children: [
          for (final (value, label) in options)
            ListTile(
              contentPadding: EdgeInsets.zero,
              minTileHeight: AppSpacing.minTouch,
              title: Text(label),
              selected: value == current,
              trailing: value == current
                  ? Icon(Icons.check_rounded, color: c.primary)
                  : null,
              onTap: () => Navigator.pop(context, (value,)),
            ),
        ],
      ),
    );
  });
}

Future<void> _export(BuildContext context, WidgetRef ref) async {
  final box = context.findRenderObject() as RenderBox?;
  final data = await ref.read(appDatabaseProvider).exportAll();
  final json = const JsonEncoder.withIndent('  ').convert(data);
  final name = 'fidan-${DateFormat('yyyy-MM-dd').format(DateTime.now())}.json';
  await SharePlus.instance.share(
    ShareParams(
      files: [
        XFile.fromData(
          Uint8List.fromList(utf8.encode(json)),
          mimeType: 'application/json',
        ),
      ],
      fileNameOverrides: [name],
      sharePositionOrigin: box == null
          ? null
          : box.localToGlobal(Offset.zero) & box.size,
    ),
  );
}

Future<void> _confirmDeleteAll(BuildContext context, WidgetRef ref) async {
  final l10n = context.l10n;
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => const _DeleteAllDialog(),
  );
  if (ok != true) return;
  await resetLocalData(ref, l10n);
  if (context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.deleteAllDone)));
  }
}

/// "SİL" (DELETE) yazdırarak onay.
class _DeleteAllDialog extends StatefulWidget {
  const _DeleteAllDialog();

  @override
  State<_DeleteAllDialog> createState() => _DeleteAllDialogState();
}

class _DeleteAllDialogState extends State<_DeleteAllDialog> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final word = l10n.deleteWord;
    final ready = _text.text.trim() == word;
    return AlertDialog(
      title: Text(l10n.deleteAllTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.deleteAllBody),
          const SizedBox(height: AppSpacing.l),
          TextField(
            controller: _text,
            autofocus: true,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(labelText: l10n.deleteAllPrompt(word)),
            onChanged: (_) => setState(() {}),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.cancel),
        ),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: c.error),
          onPressed: ready ? () => Navigator.pop(context, true) : null,
          child: Text(l10n.deleteAllConfirm),
        ),
      ],
    );
  }
}

/// Grup: büyük harf başlık (12 pt 800) ve kart içinde satırlar.
class _Group extends StatelessWidget {
  const _Group({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(
              left: AppSpacing.l,
              bottom: AppSpacing.s,
            ),
            child: Semantics(
              header: true,
              child: Text(
                context.l10n.upper(title),
                style: AppTypography.small.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  fontVariations: const [FontVariation.weight(800)],
                  letterSpacing: 0.6,
                  color: c.textSecondary,
                ),
              ),
            ),
          ),
          FidanCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < children.length; i++) ...[
                  if (i > 0) Divider(height: 1, indent: 16, color: c.line),
                  children[i],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ValueRow extends StatelessWidget {
  const _ValueRow({
    required this.label,
    required this.onTap,
    this.value,
    this.danger = false,
  });

  final String label;
  final String? value;
  final bool danger;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final below = value != null && context.bigText;
    return ListTile(
      minTileHeight: AppSpacing.minTouch,
      title: Text(
        label,
        style: AppTypography.body.copyWith(color: danger ? c.error : c.text),
      ),
      // Büyük yazıda değer adın altına iner; ad kelime ortasından bölünmez.
      subtitle: !below
          ? null
          : Text(
              value!,
              style: AppTypography.small.copyWith(color: c.textSecondary),
            ),
      trailing: danger
          ? null
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (value != null && !below)
                  Text(
                    value!,
                    style: AppTypography.body.copyWith(color: c.textSecondary),
                  ),
                Icon(Icons.chevron_right_rounded, color: c.textSecondary),
              ],
            ),
      onTap: onTap,
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.label,
    required this.value,
    required this.onChanged,
    this.hint,
  });

  final String label;
  final bool value;
  final String? hint;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SwitchListTile(
      value: value,
      onChanged: onChanged,
      title: Text(label, style: AppTypography.body.copyWith(color: c.text)),
      subtitle: hint == null
          ? null
          : Text(
              hint!,
              style: AppTypography.small.copyWith(color: c.textSecondary),
            ),
    );
  }
}
