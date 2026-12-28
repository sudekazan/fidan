import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:fidan/data/database/app_database.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('İlk kurulumda 8 tür var, yalnızca Çam açık', () async {
    final all = await db.select(db.species).get();
    expect(all.map((s) => s.id), unorderedEquals(speciesIds));
    final unlocked = all.where((s) => s.isUnlocked).map((s) => s.id);
    expect(unlocked, [starterSpeciesId]);
  });

  test('Tek ilerleme satırı varsayılan değerlerle gelir', () async {
    final rows = await db.select(db.userProgress).get();
    expect(rows, hasLength(1));
    expect(rows.single.coins, 5);
    expect(rows.single.dailyGoalMinutes, 60);
  });

  test('Seans UUID ve zaman damgalarıyla kaydedilir', () async {
    final tagId = await db
        .into(db.tags)
        .insertReturning(TagsCompanion.insert(name: 'Study', colorIndex: 0));
    final s = await db
        .into(db.sessions)
        .insertReturning(
          SessionsCompanion.insert(
            startedAt: DateTime(2026, 12, 21, 10),
            mode: SessionMode.pomodoro,
            plannedSeconds: const Value(1500),
            status: SessionStatus.running,
            tagId: Value(tagId.id),
            speciesId: starterSpeciesId,
          ),
        );
    expect(s.id, hasLength(36));
    expect(s.status, SessionStatus.running);
    expect(s.deletedAt, isNull);
    expect(s.createdAt, isNotNull);
  });

  test('2. sürümden geçişte veriler kalır, başlangıç çiftliği gelir', () async {
    final dir = await Directory.systemTemp.createTemp('fidan_db');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/fidan.sqlite');
    final old = AppDatabase(NativeDatabase(file));
    await old
        .into(old.tags)
        .insert(TagsCompanion.insert(name: 'Study', colorIndex: 0));
    await old.customStatement('UPDATE user_progress SET coins = 42, xp = 90');
    await old.customStatement('DROP TABLE farm_items');
    await old.customStatement('PRAGMA user_version = 2');
    await old.close();

    final upgraded = AppDatabase(NativeDatabase(file));
    final farm = await upgraded.select(upgraded.farmItems).get();
    expect(
      farm.map((r) => r.id),
      unorderedEquals(['house_1', 'board_1', 'field_1']),
    );
    final p = await upgraded.select(upgraded.userProgress).getSingle();
    expect((p.coins, p.xp), (42, 90));
    expect(await upgraded.select(upgraded.tags).get(), hasLength(1));
    await upgraded.close();
  });

  test('Tüm verileri sil çiftliği başa döndürür', () async {
    await db
        .into(db.farmItems)
        .insert(FarmItemsCompanion.insert(id: 'cow_1', kind: 'cow'));
    await db.resetAll();
    final farm = await db.select(db.farmItems).get();
    expect(farm, hasLength(3));
    expect((await db.exportAll())['farmItems'], hasLength(3));
    final progress = await db.select(db.userProgress).getSingle();
    expect(progress.dailyGoalMinutes, 60);
  });

  test('Etiket rengi 0–7 dışında olamaz', () async {
    expect(
      () => db
          .into(db.tags)
          .insert(TagsCompanion.insert(name: 'X', colorIndex: 8)),
      throwsA(isA<SqliteException>()),
    );
  });
}
