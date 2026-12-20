import 'dart:ui' show PlatformDispatcher;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database/app_database.dart';
import '../../data/repositories/session_repository.dart';
import '../../features/timer/focus_timer.dart';

import 'package:material_ui/material_ui.dart' show Locale;

import '../../l10n/l10n.dart';
import '../rules/game_rules.dart';
import '../settings/settings.dart';
import 'notifications.dart';

/// Seri hatırlatmasının saati.
const streakReminderHour = 20;

/// Önümüzdeki günlerin hatırlatmaları. Her gün en fazla 1 günlük ve
/// 1 seri hatırlatması olur (günde en fazla 2).
List<Reminder> planReminders({
  required AppSettings settings,
  required StreakState streak,
  required bool focusedToday,
  required DateTime now,
  required AppLocalizations l10n,
}) {
  final today = DateTime(now.year, now.month, now.day);
  final out = <Reminder>[];

  final minutes = settings.dailyReminderMinutes;
  if (settings.dailyReminder && minutes != null) {
    for (var d = 0; d < 7; d++) {
      final at = DateTime(
        today.year,
        today.month,
        today.day + d,
      ).add(Duration(minutes: minutes));
      if (d == 0 && (focusedToday || !at.isAfter(now))) continue;
      out.add(Reminder(at: at, body: l10n.dailyReminder));
    }
  }

  if (settings.streakReminder) {
    final n = visibleStreak(streak, now);
    if (n >= 3) {
      final day = focusedToday ? 1 : 0;
      final at = DateTime(
        today.year,
        today.month,
        today.day + day,
        streakReminderHour,
      );
      if (at.isAfter(now)) {
        out.add(Reminder(at: at, body: l10n.streakReminder(n), streak: true));
      }
    }
  }
  return out;
}

/// Hatırlatmaları veritabanındaki güncel duruma göre yeniden planlar.
class ReminderService {
  ReminderService(this._ref);
  final Ref _ref;

  Future<void> refresh() async {
    final db = _ref.read(appDatabaseProvider);
    final now = _ref.read(clockProvider)();
    final today = DateTime(now.year, now.month, now.day);
    final focused = await _ref
        .read(sessionRepositoryProvider)
        .focusBetween(today, today.add(const Duration(days: 1)));
    final p = await db.select(db.userProgress).getSingle();
    final settings = _ref.read(settingsProvider);
    final code =
        settings.localeCode ?? PlatformDispatcher.instance.locale.languageCode;
    final reminders = planReminders(
      settings: settings,
      streak: StreakState(
        current: p.currentStreak,
        best: p.bestStreak,
        freezes: p.streakFreezes,
        lastFocusDate: p.lastFocusDate,
      ),
      focusedToday: focused > Duration.zero,
      now: now,
      l10n: lookupAppLocalizations(_locale(code)),
    );
    await _ref.read(focusNotificationsProvider).scheduleReminders(reminders);
  }
}

final reminderServiceProvider = Provider<ReminderService>(ReminderService.new);

Locale _locale(String code) => Locale(code == 'tr' ? 'tr' : 'en');
