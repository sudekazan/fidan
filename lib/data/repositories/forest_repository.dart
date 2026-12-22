import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/rules/game_rules.dart';
import '../../features/timer/focus_timer.dart';
import '../database/app_database.dart';

/// Ormandaki bir ağaç (tamamlanan ya da kuruyan seans).
class ForestTree {
  const ForestTree(this.session);
  final Session session;

  bool get withered => session.status == SessionStatus.withered;
}

/// Bir dönemin ormanı ve özeti.
class ForestData {
  const ForestData({
    required this.trees,
    required this.planted,
    required this.withered,
    required this.focus,
  });

  /// Dikildikleri sırayla; temizlenen kuru ağaçlar yok.
  final List<ForestTree> trees;
  final int planted;

  /// Kuruyan seans sayısı (temizlenenler dahil, istatistikte kalırlar).
  final int withered;
  final Duration focus;

  int get liveTrees => trees.where((t) => !t.withered).length;
}

enum ClearResult { cleared, notEnoughCoins }

class ForestRepository {
  ForestRepository(this._db, this._clock);

  final AppDatabase _db;
  final Clock _clock;

  /// [from, to) aralığında başlayan bitmiş seanslardan orman.
  Stream<ForestData> watchForest(DateTime from, DateTime to) =>
      watchSessions(from, to).map(forestFrom);

  /// Aralıktaki bitmiş seanslar, başlangıç sırasıyla.
  Stream<List<Session>> watchSessions(DateTime from, DateTime to) {
    final q = _db.select(_db.sessions)
      ..where(
        (s) =>
            s.status.equalsValue(SessionStatus.running).not() &
            s.deletedAt.isNull() &
            s.startedAt.isBiggerOrEqualValue(from) &
            s.startedAt.isSmallerThanValue(to),
      )
      ..orderBy([(s) => OrderingTerm.asc(s.startedAt)]);
    return q.watch();
  }

  /// Kuru ağacı 20 coin'e ormandan kaldırır; seans istatistikte kalır.
  Future<ClearResult> clearWithered(String sessionId) {
    return _db.transaction(() async {
      final p = await _db.select(_db.userProgress).getSingle();
      if (p.coins < clearWitheredCost) return ClearResult.notEnoughCoins;
      final now = _clock();
      final s = await (_db.select(
        _db.sessions,
      )..where((s) => s.id.equals(sessionId))).getSingle();
      await _db
          .update(_db.sessions)
          .replace(s.copyWith(clearedAt: Value(now), updatedAt: now));
      await _db.enqueueSync('sessions', s.id, 'update');
      await _db
          .update(_db.userProgress)
          .replace(
            p.copyWith(coins: p.coins - clearWitheredCost, updatedAt: now),
          );
      await _db.enqueueSync('user_progress', p.id, 'update');
      return ClearResult.cleared;
    });
  }
}

/// Seans listesinden orman: kronometrede 10 dk altı tamamlananlar ağaç
/// dikmez; temizlenen kuru ağaçlar görünmez.
ForestData forestFrom(List<Session> sessions) {
  final trees = <ForestTree>[];
  var planted = 0;
  var withered = 0;
  var focus = 0;
  for (final s in sessions) {
    if (s.status == SessionStatus.completed) {
      focus += s.actualSeconds;
      final tree = plantsTree(
        isStopwatch: s.mode == SessionMode.stopwatch,
        focused: Duration(seconds: s.actualSeconds),
      );
      if (tree) {
        planted++;
        trees.add(ForestTree(s));
      }
    } else if (s.status == SessionStatus.withered) {
      withered++;
      if (s.clearedAt == null) trees.add(ForestTree(s));
    }
  }
  return ForestData(
    trees: trees,
    planted: planted,
    withered: withered,
    focus: Duration(seconds: focus),
  );
}

final forestRepositoryProvider = Provider<ForestRepository>(
  (ref) => ForestRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(clockProvider),
  ),
);

/// Tarih aralığı: [from] dahil, [to] hariç.
typedef DateRange = ({DateTime from, DateTime to});

/// Aralıktaki bitmiş seanslar (Orman ve İstatistik).
final sessionsInRangeProvider = StreamProvider.family<List<Session>, DateRange>(
  (ref, r) => ref.watch(forestRepositoryProvider).watchSessions(r.from, r.to),
);
