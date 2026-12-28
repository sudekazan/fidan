import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/rules/farm_rules.dart';
import '../../core/rules/game_rules.dart';
import 'tables.dart';

export 'tables.dart';

part 'app_database.g.dart';

/// Başlangıç ağacı: ücretsiz ve ilk açılışta açık.
const starterSpeciesId = 'cam';

/// Tüm ağaç türlerinin kimlikleri (8 temel tür fiyat sırasıyla, sonra Pro).
final speciesIds = [for (final s in speciesCatalog) s.id];

@DriftDatabase(
  tables: [
    Sessions,
    Tags,
    Species,
    Badges,
    UserProgress,
    CoachPlans,
    FarmItems,
    SyncQueue,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'fidan'));

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _seed();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.addColumn(sessions, sessions.clearedAt);
      if (from < 3) {
        await m.createTable(farmItems);
        await _seedFarm();
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      // Sonradan eklenen türlerin (Pro) satırı eski kurulumlarda yok.
      if (!details.wasCreated) {
        await batch((b) {
          b.insertAll(species, [
            for (final id in speciesIds) SpeciesCompanion.insert(id: id),
          ], mode: InsertMode.insertOrIgnore);
        });
      }
    },
  );

  /// Çevrimdışı değişikliği senkron kuyruğuna yazar (3. aşamada sunucuya gider).
  Future<void> enqueueSync(String table, String recordId, String operation) =>
      into(syncQueue).insert(
        SyncQueueCompanion.insert(
          targetTable: table,
          recordId: recordId,
          operation: operation,
        ),
      );

  /// Tüm verileri siler ve ilk kurulum hâline döner (Ayarlar > Tüm
  /// verileri sil). Seanslar etiketlere bağlı olduğu için önce silinir.
  Future<void> resetAll() => transaction(() async {
    for (final t in <TableInfo>[
      sessions,
      coachPlans,
      farmItems,
      syncQueue,
      badges,
      species,
      userProgress,
      tags,
    ]) {
      await delete(t).go();
    }
    await _seed();
  });

  /// Dışa aktarma için tüm tablolar (senkron kuyruğu hariç).
  Future<Map<String, Object?>> exportAll() async => {
    'app': 'fidan',
    'exportedAt': DateTime.now().toUtc().toIso8601String(),
    'sessions': [for (final r in await select(sessions).get()) r.toJson()],
    'tags': [for (final r in await select(tags).get()) r.toJson()],
    'species': [for (final r in await select(species).get()) r.toJson()],
    'badges': [for (final r in await select(badges).get()) r.toJson()],
    'userProgress': [
      for (final r in await select(userProgress).get()) r.toJson(),
    ],
    'coachPlans': [for (final r in await select(coachPlans).get()) r.toJson()],
    'farmItems': [for (final r in await select(farmItems).get()) r.toJson()],
  };

  /// İlk kurulumda: 8 tür (yalnızca Çam açık), tek ilerleme satırı ve
  /// başlangıç çiftliği.
  /// Başlangıç etiketleri (Ders, İş, Okuma) 2. aşamada ilk açılışla eklenecek.
  Future<void> _seed() async {
    final now = DateTime.now();
    await batch((b) {
      b.insertAll(species, [
        for (final id in speciesIds)
          SpeciesCompanion.insert(
            id: id,
            isUnlocked: Value(id == starterSpeciesId),
            unlockedAt: Value(id == starterSpeciesId ? now : null),
          ),
      ]);
      b.insert(
        userProgress,
        UserProgressCompanion.insert(
          coins: const Value(startingCoins),
          dailyGoalMinutes: const Value(defaultDailyGoal),
        ),
      );
    });
    await _seedFarm();
  }

  /// Başlangıç çiftliği: ev, ilan panosu ve buğday ekili bir tarla.
  Future<void> _seedFarm() => batch((b) {
    b.insertAll(farmItems, [
      FarmItemsCompanion.insert(
        id: 'house_1',
        kind: 'house',
        cellI: const Value(-11),
        cellJ: const Value(-5),
      ),
      FarmItemsCompanion.insert(
        id: 'board_1',
        kind: 'board',
        cellI: const Value(8),
        cellJ: const Value(9),
      ),
      FarmItemsCompanion.insert(
        id: 'field_1',
        kind: 'field',
        crop: const Value('wheat'),
        cellI: const Value(-8),
        cellJ: const Value(-2),
      ),
    ]);
  });
}

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
