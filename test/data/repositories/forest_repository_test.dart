import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:fidan/data/database/app_database.dart';
import 'package:fidan/data/repositories/forest_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late ForestRepository repo;
  final now = DateTime(2026, 12, 17, 15);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = ForestRepository(db, () => now);
  });
  tearDown(() => db.close());

  Future<String> add(
    SessionStatus status, {
    SessionMode mode = SessionMode.pomodoro,
    int seconds = 1500,
    DateTime? at,
  }) async {
    final id = newId();
    await db
        .into(db.sessions)
        .insert(
          SessionsCompanion.insert(
            id: Value(id),
            startedAt: at ?? now.subtract(const Duration(hours: 1)),
            mode: mode,
            status: status,
            speciesId: 'cam',
            actualSeconds: Value(seconds),
          ),
        );
    return id;
  }

  Future<void> setCoins(int c) =>
      (db.update(db.userProgress))
          .write(UserProgressCompanion(coins: Value(c)));

  Stream<ForestData> today() =>
      repo.watchForest(DateTime(2026, 12, 17), DateTime(2026, 12, 18));

  test(
    'tamamlanan ve kuruyanlar ağaç olur; kısa kronometre ağaç dikmez',
    () async {
      await add(SessionStatus.completed);
      await add(SessionStatus.withered, seconds: 300);
      await add(
        SessionStatus.completed,
        mode: SessionMode.stopwatch,
        seconds: 300,
      );
      await add(SessionStatus.running);
      await add(SessionStatus.completed, at: DateTime(2026, 12, 16, 10));
      final f = await today().first;
      expect(f.trees, hasLength(2));
      expect(f.planted, 1);
      expect(f.withered, 1);
      expect(f.liveTrees, 1);
      expect(f.focus, const Duration(seconds: 1800));
    },
  );

  test('kuru ağacı temizlemek 20 coin; istatistikte kalır', () async {
    final id = await add(SessionStatus.withered);
    await setCoins(25);
    expect(await repo.clearWithered(id), ClearResult.cleared);
    final f = await today().first;
    expect(f.trees, isEmpty);
    expect(f.withered, 1);
    final p = await db.select(db.userProgress).getSingle();
    expect(p.coins, 5);
    final queue = await db.select(db.syncQueue).get();
    expect(
      queue.map((q) => q.targetTable),
      containsAll(['sessions', 'user_progress']),
    );
  });

  test('coin yetmezse temizlenmez', () async {
    final id = await add(SessionStatus.withered);
    await setCoins(19);
    expect(await repo.clearWithered(id), ClearResult.notEnoughCoins);
    expect((await today().first).trees, hasLength(1));
  });
}
