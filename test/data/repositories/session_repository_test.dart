import 'package:drift/native.dart';
import 'package:fidan/core/rules/farm_rules.dart';
import 'package:fidan/core/rules/game_rules.dart';
import 'package:fidan/data/database/app_database.dart';
import 'package:fidan/data/repositories/progress_repository.dart';
import 'package:fidan/data/repositories/session_repository.dart';
import 'package:fidan/data/repositories/tag_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late DateTime now;
  late SessionRepository sessions;
  late ProgressRepository progress;
  const min25 = Duration(minutes: 25);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime(2026, 12, 21, 10);
    sessions = SessionRepository(db, () => now);
    progress = ProgressRepository(db, () => now);
  });
  tearDown(() => db.close());

  Future<SessionResult> focus(
    Duration d, {
    SessionMode mode = SessionMode.pomodoro,
    bool cycle = false,
  }) async {
    final s = await sessions.start(
      mode: mode,
      speciesId: starterSpeciesId,
      plannedSeconds: mode == SessionMode.pomodoro ? d.inSeconds : null,
    );
    now = now.add(d);
    return sessions.complete(s.id, focused: d, completesCycle: cycle);
  }

  test('başlayan seans "running" olarak hemen yazılır', () async {
    final s = await sessions.start(
      mode: SessionMode.pomodoro,
      speciesId: starterSpeciesId,
      plannedSeconds: 1500,
    );
    expect((await sessions.running())?.id, s.id);
    expect(await sessions.hasAny(), isFalse);
  });

  test(
    'ilk tamamlanan seans: +1 coin, 25 XP, seri 1, İlk Fidan rozeti',
    () async {
      final r = await focus(min25);
      expect(r.plantedTree, isTrue);
      expect(r.coins, 1);
      expect(r.xp, 25);
      expect(r.streak, 1);
      expect(r.newBadges, [BadgeId.firstTree]);
      final p = await db.select(db.userProgress).getSingle();
      expect(p.coins, startingCoins + 1);
      expect(p.xp, 25);
      expect(await sessions.running(), isNull);
      expect(await sessions.hasAny(), isTrue);
    },
  );

  test(
    'aynı gün ikinci seansta günlük bonus yok, rozet tekrar verilmez',
    () async {
      await focus(min25);
      final r = await focus(min25);
      expect(r.coins, 0);
      expect(r.newBadges, isEmpty);
    },
  );

  test('döngü tamamlanınca +3 ve Tam Döngü rozeti', () async {
    await focus(min25);
    final r = await focus(min25, cycle: true);
    expect(r.coins, 3);
    expect(r.newBadges, contains(BadgeId.fullCycle));
  });

  test('seviye atlama: 60 XP ile 2. seviye', () async {
    await focus(const Duration(minutes: 45));
    final r = await focus(const Duration(minutes: 15));
    expect(r.newLevel, 2);
  });

  test('kronometrede 10 dk altı: ağaç ve coin yok, XP var', () async {
    final r = await focus(
      const Duration(minutes: 9),
      mode: SessionMode.stopwatch,
    );
    expect(r.plantedTree, isFalse);
    expect(r.coins, 0);
    expect(r.xp, 9);
    expect(r.streak, 0);
    expect(r.newBadges, isEmpty);
  });

  test('kuruyan seans coin ve XP vermez, Sadık sayacını sıfırlar', () async {
    final s = await sessions.start(
      mode: SessionMode.pomodoro,
      speciesId: starterSpeciesId,
      plannedSeconds: 1500,
    );
    final r = await sessions.wither(s.id, focused: const Duration(minutes: 7));
    expect(r.session.status, SessionStatus.withered);
    expect(r.coins, 0);
    final p = await db.select(db.userProgress).getSingle();
    expect(p.coins, startingCoins);
    expect(p.xp, 0);
  });

  test('Sadık: kurumadan 20 seans', () async {
    for (var i = 0; i < 19; i++) {
      final r = await focus(const Duration(minutes: 5));
      expect(r.newBadges, isNot(contains(BadgeId.loyal)));
    }
    final r = await focus(const Duration(minutes: 5));
    expect(r.newBadges, contains(BadgeId.loyal));
  });

  test('ertesi gün seri 2 olur', () async {
    await focus(min25);
    now = DateTime(2026, 12, 22, 9);
    final r = await focus(min25);
    expect(r.streak, 2);
    expect(r.coins, 1); // yeni günün ilk ağacı
  });

  test('her yazma senkron kuyruğuna düşer', () async {
    await focus(min25);
    final q = await db.select(db.syncQueue).get();
    expect(q.map((e) => e.targetTable).toSet(), {
      'sessions',
      'user_progress',
      'farm_items',
      'badges',
    });
  });

  group('Ağaç açma', () {
    test('coin yetmiyorsa açılmaz', () async {
      expect(
        await progress.unlockSpecies('zeytin'),
        UnlockResult.notEnoughCoins,
      );
    });

    test('coin yetiyorsa açılır ve coin düşer', () async {
      final p = await db.select(db.userProgress).getSingle();
      await db.update(db.userProgress).replace(p.copyWith(coins: 35));
      expect(await progress.unlockSpecies('zeytin'), UnlockResult.unlocked);
      expect((await db.select(db.userProgress).getSingle()).coins, 5);
      expect(
        await progress.unlockSpecies('zeytin'),
        UnlockResult.alreadyUnlocked,
      );
    });

    test('Pro türleri Meyve Bahçesi rozetine sayılmaz', () async {
      final p = await db.select(db.userProgress).getSingle();
      await db.update(db.userProgress).replace(p.copyWith(coins: 10000));
      // Bir temel tür eksik, bütün Pro türleri açık.
      for (final s in speciesCatalog.skip(1)) {
        if (s.id != baseSpecies.last.id) await progress.unlockSpecies(s.id);
      }
      expect(await db.select(db.badges).get(), isEmpty);
    });

    test('8 temel türün hepsi açılınca Meyve Bahçesi rozeti', () async {
      final p = await db.select(db.userProgress).getSingle();
      await db.update(db.userProgress).replace(p.copyWith(coins: 10000));
      for (final s in speciesCatalog.skip(1)) {
        await progress.unlockSpecies(s.id);
      }
      final badges = await db.select(db.badges).get();
      expect(badges.map((b) => b.id), [BadgeId.collector.id]);
    });
  });

  group('Etiketler', () {
    test('başlangıç etiketleri bir kez eklenir', () async {
      final tags = TagRepository(db);
      final first = await tags.ensureDefaults(['Study', 'Work', 'Reading']);
      expect(first, isNotNull);
      expect(await tags.ensureDefaults(['Study', 'Work', 'Reading']), isNull);
      final all = await tags.watchActive().first;
      expect(all.map((t) => t.name), ['Study', 'Work', 'Reading']);
      expect(all.map((t) => t.colorIndex), [0, 1, 2]);
    });
  });
}
