import 'package:fidan/core/rules/game_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const m = Duration(minutes: 1);

  group('Ağaç dikme', () {
    test('Pomodoro her zaman, kronometre en az 10 dk', () {
      expect(plantsTree(isStopwatch: false, focused: m * 5), isTrue);
      expect(plantsTree(isStopwatch: true, focused: m * 9), isFalse);
      expect(plantsTree(isStopwatch: true, focused: m * 10), isTrue);
    });
  });

  group('Coin', () {
    int coins(
      int min, {
      bool tree = true,
      bool cycle = false,
      bool first = false,
      bool pro = false,
    }) => coinsForSession(
      focused: m * min,
      plantedTree: tree,
      completesCycle: cycle,
      firstTreeOfDay: first,
      isPro: pro,
    );

    test('her 5 dk 1 coin: 25 dk = 5', () {
      expect(coins(25), 5);
      expect(coins(24), 4);
      expect(coins(4), 0);
    });
    test('döngü bonusu +3, günün ilk ağacı +1', () {
      expect(coins(25, cycle: true), 8);
      expect(coins(25, first: true), 6);
      expect(coins(25, cycle: true, first: true), 9);
    });
    test('ağaç dikmeyen seans coin vermez', () {
      expect(coins(9, tree: false, first: true), 0);
    });
    test('Pro 2 kat', () {
      expect(coins(25, first: true, pro: true), 12);
    });
  });

  group('XP ve seviye', () {
    test('dakika başı 1 XP, kuruyan seans 0', () {
      expect(xpForSession(focused: m * 25, withered: false), 25);
      expect(xpForSession(focused: m * 25, withered: true), 0);
    });
    test(
      'belgedeki örnekler: 2. seviye 1 sa, 3. seviye 3 sa, 10. seviye 45 sa',
      () {
        expect(totalXpForLevel(2), 60);
        expect(totalXpForLevel(3), 180);
        expect(totalXpForLevel(10), 45 * 60);
        expect(levelForXp(0), 1);
        expect(levelForXp(59), 1);
        expect(levelForXp(60), 2);
        expect(levelForXp(179), 2);
        expect(levelForXp(180), 3);
        expect(levelForXp(2700), 10);
      },
    );
    test('seviye çubuğu', () {
      final p = LevelProgress.fromXp(100); // 2. seviye, 60'tan sonra 40 XP
      expect(p.level, 2);
      expect(p.xpIntoLevel, 40);
      expect(p.xpForNext, 120);
    });
    test('seviye adları', () {
      expect(titleForLevel(1), LevelTitle.seed);
      expect(titleForLevel(2), LevelTitle.seed);
      expect(titleForLevel(3), LevelTitle.sprout);
      expect(titleForLevel(5), LevelTitle.sprout);
      expect(titleForLevel(6), LevelTitle.sapling);
      expect(titleForLevel(9), LevelTitle.sapling);
      expect(titleForLevel(10), LevelTitle.tree);
      expect(titleForLevel(15), LevelTitle.grove);
      expect(titleForLevel(19), LevelTitle.grove);
      expect(titleForLevel(20), LevelTitle.forest);
    });
  });

  group('Seri', () {
    final d1 = DateTime(2026, 12, 21, 10);
    DateTime day(int n, [int hour = 10]) => DateTime(2026, 12, 20 + n, hour);

    test('ilk ağaç seriyi 1 yapar, aynı gün değiştirmez', () {
      var s = onTreePlanted(const StreakState(), d1);
      expect(s.current, 1);
      expect(s.best, 1);
      expect(onTreePlanted(s, day(1, 23)), s);
    });

    test('art arda günler seriyi artırır', () {
      var s = const StreakState();
      for (var i = 1; i <= 3; i++) {
        s = onTreePlanted(s, day(i));
      }
      expect(s.current, 3);
      expect(s.best, 3);
    });

    test('gece yarısı sınırı yerel saate göredir', () {
      var s = onTreePlanted(const StreakState(), day(1, 23));
      s = onTreePlanted(s, day(2, 0));
      expect(s.current, 2);
    });

    test('her 7 günde 1 koruyucu, en fazla 2', () {
      var s = const StreakState();
      for (var i = 1; i <= 21; i++) {
        s = onTreePlanted(s, day(i));
      }
      expect(s.current, 21);
      expect(s.freezes, 2);
    });

    test('Pro: her 5 günde 1, en fazla 3', () {
      var s = const StreakState();
      for (var i = 1; i <= 20; i++) {
        s = onTreePlanted(s, day(i), rule: FreezeRule.pro);
      }
      expect(s.freezes, 3);
    });

    test('tek gün kaçınca koruyucu kullanılır, seri bozulmaz', () {
      const s = StreakState(current: 5, best: 5, freezes: 1);
      final last = day(5);
      final after = onTreePlanted(
        StreakState(
          current: s.current,
          best: s.best,
          freezes: 1,
          lastFocusDate: last,
        ),
        day(7),
      );
      expect(after.current, 6);
      expect(after.freezes, 0);
    });

    test(
      'koruyucu yoksa ya da 2+ gün kaçtıysa seri 1\'den başlar, en iyi kalır',
      () {
        final noFreeze = StreakState(
          current: 5,
          best: 5,
          lastFocusDate: day(5),
        );
        expect(onTreePlanted(noFreeze, day(7)).current, 1);
        expect(onTreePlanted(noFreeze, day(7)).best, 5);
        final twoDays = StreakState(
          current: 5,
          best: 5,
          freezes: 2,
          lastFocusDate: day(5),
        );
        final after = onTreePlanted(twoDays, day(8));
        expect(after.current, 1);
        expect(after.freezes, 2);
      },
    );

    test('ekranda görünen seri ve bozulma', () {
      final s = StreakState(current: 4, best: 4, lastFocusDate: day(5));
      expect(visibleStreak(s, day(5)), 4);
      expect(visibleStreak(s, day(6)), 4); // bugün henüz dikmedi
      expect(visibleStreak(s, day(7)), 0);
      expect(streakLost(s, day(7)), isTrue);
      final f = StreakState(
        current: 4,
        best: 4,
        freezes: 1,
        lastFocusDate: day(5),
      );
      expect(visibleStreak(f, day(7)), 4);
      expect(streakLost(f, day(7)), isFalse);
      expect(streakLost(const StreakState(), day(7)), isFalse);
    });
  });

  group('Rozetler', () {
    test('saat aralıkları', () {
      expect(isEarlyBirdTime(DateTime(2026, 1, 1, 3, 59)), isFalse);
      expect(isEarlyBirdTime(DateTime(2026, 1, 1, 4)), isTrue);
      expect(isEarlyBirdTime(DateTime(2026, 1, 1, 8, 59)), isTrue);
      expect(isEarlyBirdTime(DateTime(2026, 1, 1, 9)), isFalse);
      expect(isNightOwlTime(DateTime(2026, 1, 1, 21, 59)), isFalse);
      expect(isNightOwlTime(DateTime(2026, 1, 1, 22)), isTrue);
      expect(isNightOwlTime(DateTime(2026, 1, 1, 3, 59)), isTrue);
      expect(isNightOwlTime(DateTime(2026, 1, 1, 4)), isFalse);
    });

    test('hiçbir şey yokken rozet yok', () {
      expect(earnedBadges(const BadgeStats()), isEmpty);
    });

    test('14 rozetin her biri kendi eşiğinde kazanılır', () {
      Set<BadgeId> e(BadgeStats s) => earnedBadges(s);
      expect(e(const BadgeStats(treesPlanted: 1)), {BadgeId.firstTree});
      expect(e(const BadgeStats(earlyBirdSessions: 4)), isEmpty);
      expect(e(const BadgeStats(earlyBirdSessions: 5)), {BadgeId.earlyBird});
      expect(e(const BadgeStats(nightOwlSessions: 5)), {BadgeId.nightOwl});
      expect(e(const BadgeStats(currentStreak: 2)), isEmpty);
      expect(e(const BadgeStats(currentStreak: 3)), {BadgeId.streak3});
      expect(e(const BadgeStats(currentStreak: 7)), {
        BadgeId.streak3,
        BadgeId.streak7,
      });
      expect(
        e(const BadgeStats(currentStreak: 30)),
        contains(BadgeId.streak30),
      );
      expect(
        e(const BadgeStats(currentStreak: 99)),
        isNot(contains(BadgeId.streak100)),
      );
      expect(
        e(const BadgeStats(currentStreak: 100)),
        contains(BadgeId.streak100),
      );
      expect(e(BadgeStats(longestSession: m * 89)), isEmpty);
      expect(e(BadgeStats(longestSession: m * 90)), {BadgeId.marathon});
      expect(e(const BadgeStats(fullCycleCompleted: true)), {
        BadgeId.fullCycle,
      });
      expect(e(const BadgeStats(consecutiveCompleted: 19)), isEmpty);
      expect(e(const BadgeStats(consecutiveCompleted: 20)), {BadgeId.loyal});
      expect(e(BadgeStats(totalFocus: m * 599)), isEmpty);
      expect(e(BadgeStats(totalFocus: m * 600)), {BadgeId.hours10});
      expect(e(BadgeStats(totalFocus: m * 6000)), {
        BadgeId.hours10,
        BadgeId.hours100,
      });
      expect(e(const BadgeStats(treesPlanted: 100)), {
        BadgeId.firstTree,
        BadgeId.grove,
      });
      expect(e(const BadgeStats(unlockedSpecies: 7)), isEmpty);
      expect(e(const BadgeStats(unlockedSpecies: 8)), {BadgeId.collector});
    });

    test('14 rozet var ve kimlikleri tekil', () {
      expect(BadgeId.values, hasLength(14));
      expect(BadgeId.values.map((b) => b.id).toSet(), hasLength(14));
      expect(BadgeId.fromId('first_tree'), BadgeId.firstTree);
      expect(BadgeId.fromId('yok'), isNull);
    });
  });

  test('8 tür ve fiyatlar belgedeki gibi, 4 Pro tür', () {
    expect(speciesCatalog.where((s) => s.pro).map((s) => s.id), [
      'akcaagac',
      'manolya',
      'karlicam',
      'morsalkim',
    ]);
    expect(baseSpecies.map((s) => s.price), [
      0,
      30,
      60,
      100,
      150,
      220,
      300,
      400,
    ]);
  });
}
