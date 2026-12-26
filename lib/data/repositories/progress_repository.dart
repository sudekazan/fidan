import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/rules/game_rules.dart';
import '../../features/timer/focus_timer.dart';
import '../database/app_database.dart';

/// Ağaç açma sonucu.
enum UnlockResult { unlocked, notEnoughCoins, alreadyUnlocked }

/// Kullanıcı ilerlemesi (coin, XP, seri), ağaç türleri ve rozetler.
class ProgressRepository {
  ProgressRepository(this._db, this._clock);

  final AppDatabase _db;
  final Clock _clock;

  Stream<UserProgressData> watchProgress() =>
      _db.select(_db.userProgress).watchSingle();

  Stream<List<SpeciesData>> watchSpecies() => _db.select(_db.species).watch();

  Stream<List<Badge>> watchBadges() => _db.select(_db.badges).watch();

  /// Günlük odak hedefi (dakika).
  Future<void> setDailyGoal(int minutes) => _db.transaction(() async {
    final p = await _db.select(_db.userProgress).getSingle();
    if (p.dailyGoalMinutes == minutes) return;
    await _db
        .update(_db.userProgress)
        .replace(p.copyWith(dailyGoalMinutes: minutes, updatedAt: _clock()));
    await _db.enqueueSync('user_progress', p.id, 'update');
  });

  /// Coin harcayarak bir ağaç türünü açar. 8 temel türün hepsi açılınca
  /// Meyve Bahçesi rozeti verilir.
  Future<UnlockResult> unlockSpecies(String id) {
    return _db.transaction(() async {
      final species = await (_db.select(
        _db.species,
      )..where((s) => s.id.equals(id))).getSingle();
      if (species.isUnlocked) return UnlockResult.alreadyUnlocked;
      final price = speciesCatalog.firstWhere((s) => s.id == id).price;
      final p = await _db.select(_db.userProgress).getSingle();
      if (p.coins < price) return UnlockResult.notEnoughCoins;

      final now = _clock();
      await _db
          .update(_db.userProgress)
          .replace(p.copyWith(coins: p.coins - price, updatedAt: now));
      await _db.enqueueSync('user_progress', p.id, 'update');
      await openSpecies(_db, species, now);
      return UnlockResult.unlocked;
    });
  }
}

/// Türü açık işaretler; 8 temel türün hepsi açılınca Meyve Bahçesi rozetini
/// verir. Coin'i düşen işlemin içinde çağrılır.
Future<void> openSpecies(
  AppDatabase db,
  SpeciesData species,
  DateTime now,
) async {
  await db
      .update(db.species)
      .replace(
        species.copyWith(
          isUnlocked: true,
          unlockedAt: Value(now),
          updatedAt: now,
        ),
      );
  await db.enqueueSync('species', species.id, 'update');

  final unlocked = await (db.select(
    db.species,
  )..where((s) => s.isUnlocked)).get();
  if (openBaseSpecies(unlocked.map((s) => s.id)) < baseSpecies.length) return;
  final exists = await (db.select(
    db.badges,
  )..where((b) => b.id.equals(BadgeId.collector.id))).getSingleOrNull();
  if (exists != null) return;
  await db
      .into(db.badges)
      .insert(BadgesCompanion.insert(id: BadgeId.collector.id, earnedAt: now));
  await db.enqueueSync('badges', BadgeId.collector.id, 'insert');
}

/// Tür kullanılabilir mi: coin'le açılmış ya da Pro türü ve kullanıcı Pro.
bool speciesAvailable(SpeciesData s, bool isPro) =>
    s.isUnlocked || (isPro && (speciesInfo(s.id)?.pro ?? false));

final progressRepositoryProvider = Provider<ProgressRepository>(
  (ref) => ProgressRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(clockProvider),
  ),
);

final progressProvider = StreamProvider<UserProgressData>(
  (ref) => ref.watch(progressRepositoryProvider).watchProgress(),
);

final speciesProvider = StreamProvider<List<SpeciesData>>(
  (ref) => ref.watch(progressRepositoryProvider).watchSpecies(),
);

final badgesProvider = StreamProvider<List<Badge>>(
  (ref) => ref.watch(progressRepositoryProvider).watchBadges(),
);
