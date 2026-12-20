import 'package:fidan/core/notifications/reminder_plan.dart';
import 'package:fidan/core/rules/game_rules.dart';
import 'package:fidan/core/settings/settings.dart';
import 'package:fidan/l10n/l10n.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late AppLocalizations l10n;
  setUpAll(
    () async => l10n = await AppLocalizations.delegate.load(const Locale('en')),
  );

  final now = DateTime(2026, 12, 21, 12);
  final streak5 = StreakState(
    current: 5,
    best: 5,
    lastFocusDate: DateTime(2026, 12, 20),
  );

  test(
    'varsayılan: günlük kapalı; seri 3+ ise bugün 20:00 seri hatırlatması',
    () {
      final r = planReminders(
        settings: const AppSettings(),
        streak: streak5,
        focusedToday: false,
        now: now,
        l10n: l10n,
      );
      expect(r, hasLength(1));
      expect(r.single.at, DateTime(2026, 12, 21, 20));
      expect(
        r.single.body,
        'Keep your 5-day streak alive — 25 minutes is enough.',
      );
    },
  );

  test('bugün odaklanıldıysa seri hatırlatması yarına kayar', () {
    final r = planReminders(
      settings: const AppSettings(),
      streak: StreakState(
        current: 6,
        best: 6,
        lastFocusDate: DateTime(2026, 12, 21),
      ),
      focusedToday: true,
      now: now,
      l10n: l10n,
    );
    expect(r.single.at, DateTime(2026, 12, 22, 20));
  });

  test('seri 3 günden azsa ya da kapalıysa seri hatırlatması yok', () {
    expect(
      planReminders(
        settings: const AppSettings(),
        streak: StreakState(
          current: 2,
          best: 2,
          lastFocusDate: DateTime(2026, 12, 20),
        ),
        focusedToday: false,
        now: now,
        l10n: l10n,
      ),
      isEmpty,
    );
    expect(
      planReminders(
        settings: const AppSettings(streakReminder: false),
        streak: streak5,
        focusedToday: false,
        now: now,
        l10n: l10n,
      ),
      isEmpty,
    );
  });

  test('günlük hatırlatma 7 gün; bugün seans varsa ya da saat geçtiyse bugün atlanır', () {
    const s = AppSettings(
      dailyReminder: true,
      dailyReminderMinutes: 18 * 60,
      streakReminder: false,
    );
    final r = planReminders(
      settings: s,
      streak: const StreakState(),
      focusedToday: false,
      now: now,
      l10n: l10n,
    );
    expect(r, hasLength(7));
    expect(r.first.at, DateTime(2026, 12, 21, 18));
    final focused = planReminders(
      settings: s,
      streak: const StreakState(),
      focusedToday: true,
      now: now,
      l10n: l10n,
    );
    expect(focused.first.at, DateTime(2026, 12, 22, 18));
    const morning = AppSettings(
      dailyReminder: true,
      dailyReminderMinutes: 9 * 60,
      streakReminder: false,
    );
    final late = planReminders(
      settings: morning,
      streak: const StreakState(),
      focusedToday: false,
      now: now,
      l10n: l10n,
    );
    expect(late.first.at, DateTime(2026, 12, 22, 9));
  });

  test('saat seçilmemişse günlük hatırlatma planlanmaz', () {
    const s = AppSettings(dailyReminder: true, streakReminder: false);
    expect(
      planReminders(
        settings: s,
        streak: const StreakState(),
        focusedToday: false,
        now: now,
        l10n: l10n,
      ),
      isEmpty,
    );
  });

  test('bir günde en fazla 2 hatırlatma', () {
    const s = AppSettings(dailyReminder: true, dailyReminderMinutes: 18 * 60);
    final r = planReminders(
      settings: s,
      streak: streak5,
      focusedToday: false,
      now: now,
      l10n: l10n,
    );
    final perDay = <DateTime, int>{};
    for (final x in r) {
      final d = DateTime(x.at.year, x.at.month, x.at.day);
      perDay[d] = (perDay[d] ?? 0) + 1;
    }
    expect(perDay.values.every((n) => n <= 2), isTrue);
  });
}
