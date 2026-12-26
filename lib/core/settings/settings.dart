import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode, immutable;
import 'package:shared_preferences/shared_preferences.dart';

/// main() içinde gerçek örnekle değiştirilir.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) =>
      throw UnimplementedError('sharedPreferencesProvider override edilmeli'),
);

/// Rastgele ağaç seçimi için özel değer.
const randomSpecies = 'random';

/// Kullanıcı ayarları ve son kullanılan seçimler (cihazda saklanır).
@immutable
class AppSettings {
  const AppSettings({
    this.focusMinutes = 25,
    this.shortBreakMinutes = 5,
    this.longBreakMinutes = 15,
    this.longBreakEvery = 4,
    this.autoStartBreak = true,
    this.autoStartFocus = true,
    this.graceSeconds = 10,
    this.keepScreenOn = true,
    this.haptics = true,
    this.completionSound = 0,
    this.themeMode = ThemeMode.system,
    this.localeCode,
    this.stopwatchMode = false,
    this.tagId,
    this.speciesId = 'cam',
    this.dailyReminder = false,
    this.dailyReminderMinutes,
    this.streakReminder = true,
    this.ambientSound,
    this.forestSounds = true,
    this.blockDuringFocus = true,
    this.farmLevelSeen = 1,
  });

  /// Odak süresi (5–120 dk).
  final int focusMinutes;

  /// Kısa mola (1–30 dk).
  final int shortBreakMinutes;

  /// Uzun mola (5–60 dk).
  final int longBreakMinutes;

  /// Kaç odakta bir uzun mola (2–8).
  final int longBreakEvery;
  final bool autoStartBreak;
  final bool autoStartFocus;

  /// Uygulamadan çıkınca tanınan süre: 0, 10 ya da 30 sn.
  final int graceSeconds;
  final bool keepScreenOn;
  final bool haptics;

  /// Bitiş sesi (0–2).
  final int completionSound;
  final ThemeMode themeMode;

  /// Boşsa sistem dili.
  final String? localeCode;

  /// Son seçilen mod: kronometre mi?
  final bool stopwatchMode;

  /// Son seçilen etiket.
  final String? tagId;

  /// Son seçilen ağaç ya da [randomSpecies].
  final String speciesId;

  /// Günlük hatırlatma (varsayılan kapalı).
  final bool dailyReminder;

  /// Günlük hatırlatma saati, gece yarısından itibaren dakika. Boşsa seçilmedi.
  final int? dailyReminderMinutes;

  /// Seri hatırlatması (saat 20:00, varsayılan açık).
  final bool streakReminder;

  /// Odakta çalan arka plan sesi; boşsa kapalı.
  final String? ambientSound;

  /// Çiftlik sekmesinde kuş sesleri (varsayılan açık).
  final bool forestSounds;

  /// Uygulama engelleme modu: kapalı ya da yalnızca odak sırasında (varsayılan).
  final bool blockDuringFocus;

  /// Çiftlikte kutlaması gösterilen son seviye.
  final int farmLevelSeen;

  AppSettings copyWith({
    int? focusMinutes,
    int? shortBreakMinutes,
    int? longBreakMinutes,
    int? longBreakEvery,
    bool? autoStartBreak,
    bool? autoStartFocus,
    int? graceSeconds,
    bool? keepScreenOn,
    bool? haptics,
    int? completionSound,
    ThemeMode? themeMode,
    String? Function()? localeCode,
    bool? stopwatchMode,
    String? Function()? tagId,
    String? speciesId,
    bool? dailyReminder,
    int? Function()? dailyReminderMinutes,
    bool? streakReminder,
    String? Function()? ambientSound,
    bool? forestSounds,
    bool? blockDuringFocus,
    int? farmLevelSeen,
  }) {
    return AppSettings(
      focusMinutes: focusMinutes ?? this.focusMinutes,
      shortBreakMinutes: shortBreakMinutes ?? this.shortBreakMinutes,
      longBreakMinutes: longBreakMinutes ?? this.longBreakMinutes,
      longBreakEvery: longBreakEvery ?? this.longBreakEvery,
      autoStartBreak: autoStartBreak ?? this.autoStartBreak,
      autoStartFocus: autoStartFocus ?? this.autoStartFocus,
      graceSeconds: graceSeconds ?? this.graceSeconds,
      keepScreenOn: keepScreenOn ?? this.keepScreenOn,
      haptics: haptics ?? this.haptics,
      completionSound: completionSound ?? this.completionSound,
      themeMode: themeMode ?? this.themeMode,
      localeCode: localeCode != null ? localeCode() : this.localeCode,
      stopwatchMode: stopwatchMode ?? this.stopwatchMode,
      tagId: tagId != null ? tagId() : this.tagId,
      speciesId: speciesId ?? this.speciesId,
      dailyReminder: dailyReminder ?? this.dailyReminder,
      dailyReminderMinutes: dailyReminderMinutes != null
          ? dailyReminderMinutes()
          : this.dailyReminderMinutes,
      streakReminder: streakReminder ?? this.streakReminder,
      ambientSound: ambientSound != null ? ambientSound() : this.ambientSound,
      forestSounds: forestSounds ?? this.forestSounds,
      blockDuringFocus: blockDuringFocus ?? this.blockDuringFocus,
      farmLevelSeen: farmLevelSeen ?? this.farmLevelSeen,
    );
  }
}

class SettingsController extends Notifier<AppSettings> {
  SharedPreferences get _p => ref.read(sharedPreferencesProvider);

  @override
  AppSettings build() {
    final p = ref.watch(sharedPreferencesProvider);
    const d = AppSettings();
    return AppSettings(
      focusMinutes: p.getInt('focusMinutes') ?? d.focusMinutes,
      shortBreakMinutes: p.getInt('shortBreakMinutes') ?? d.shortBreakMinutes,
      longBreakMinutes: p.getInt('longBreakMinutes') ?? d.longBreakMinutes,
      longBreakEvery: p.getInt('longBreakEvery') ?? d.longBreakEvery,
      autoStartBreak: p.getBool('autoStartBreak') ?? d.autoStartBreak,
      autoStartFocus: p.getBool('autoStartFocus') ?? d.autoStartFocus,
      graceSeconds: p.getInt('graceSeconds') ?? d.graceSeconds,
      keepScreenOn: p.getBool('keepScreenOn') ?? d.keepScreenOn,
      haptics: p.getBool('haptics') ?? d.haptics,
      completionSound: p.getInt('completionSound') ?? d.completionSound,
      themeMode: ThemeMode.values[p.getInt('themeMode') ?? d.themeMode.index],
      localeCode: p.getString('localeCode'),
      stopwatchMode: p.getBool('stopwatchMode') ?? d.stopwatchMode,
      tagId: p.getString('tagId'),
      speciesId: p.getString('speciesId') ?? d.speciesId,
      dailyReminder: p.getBool('dailyReminder') ?? d.dailyReminder,
      dailyReminderMinutes: p.getInt('dailyReminderMinutes'),
      streakReminder: p.getBool('streakReminder') ?? d.streakReminder,
      ambientSound: p.getString('ambientSound'),
      forestSounds: p.getBool('forestSounds') ?? d.forestSounds,
      blockDuringFocus: p.getBool('blockDuringFocus') ?? d.blockDuringFocus,
      farmLevelSeen: p.getInt('farmLevelSeen') ?? d.farmLevelSeen,
    );
  }

  Future<void> update(AppSettings next) async {
    state = next;
    await Future.wait([
      _p.setInt('focusMinutes', next.focusMinutes),
      _p.setInt('shortBreakMinutes', next.shortBreakMinutes),
      _p.setInt('longBreakMinutes', next.longBreakMinutes),
      _p.setInt('longBreakEvery', next.longBreakEvery),
      _p.setBool('autoStartBreak', next.autoStartBreak),
      _p.setBool('autoStartFocus', next.autoStartFocus),
      _p.setInt('graceSeconds', next.graceSeconds),
      _p.setBool('keepScreenOn', next.keepScreenOn),
      _p.setBool('haptics', next.haptics),
      _p.setInt('completionSound', next.completionSound),
      _p.setInt('themeMode', next.themeMode.index),
      next.localeCode == null
          ? _p.remove('localeCode')
          : _p.setString('localeCode', next.localeCode!),
      _p.setBool('stopwatchMode', next.stopwatchMode),
      next.tagId == null
          ? _p.remove('tagId')
          : _p.setString('tagId', next.tagId!),
      _p.setString('speciesId', next.speciesId),
      _p.setBool('dailyReminder', next.dailyReminder),
      next.dailyReminderMinutes == null
          ? _p.remove('dailyReminderMinutes')
          : _p.setInt('dailyReminderMinutes', next.dailyReminderMinutes!),
      _p.setBool('streakReminder', next.streakReminder),
      next.ambientSound == null
          ? _p.remove('ambientSound')
          : _p.setString('ambientSound', next.ambientSound!),
      _p.setBool('forestSounds', next.forestSounds),
      _p.setBool('blockDuringFocus', next.blockDuringFocus),
      _p.setInt('farmLevelSeen', next.farmLevelSeen),
    ]);
  }
}

final settingsProvider = NotifierProvider<SettingsController, AppSettings>(
  SettingsController.new,
);
