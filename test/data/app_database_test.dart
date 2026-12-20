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
    expect(rows.single.coins, 0);
    expect(rows.single.dailyGoalMinutes, 120);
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

  test('Etiket rengi 0–7 dışında olamaz', () async {
    expect(
      () => db
          .into(db.tags)
          .insert(TagsCompanion.insert(name: 'X', colorIndex: 8)),
      throwsA(isA<SqliteException>()),
    );
  });
}
