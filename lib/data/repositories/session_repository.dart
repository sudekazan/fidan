import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/rules/game_rules.dart';
import '../../features/farm/farm_model.dart';
import '../../features/timer/focus_timer.dart';
import '../database/app_database.dart';
import 'farm_repository.dart';

/// Bir seans bitince kullanıcıya gösterilecek sonuç.
class SessionResult {
  const SessionResult({
    required this.session,
    this.plantedTree = false,
    this.coins = 0,
    this.xp = 0,
    this.newLevel,
    this.streak = 0,
    this.newBadges = const [],
    this.farmReady = const {},
    this.farm,
    this.gift = false,
  });

  final Session session;
  final bool plantedTree;
  final int coins;
  final int xp;

  /// Seviye atlandıysa yeni seviye.
  final int? newLevel;
  final int streak;
  final List<BadgeId> newBadges;

  /// Bu seansla toplanmaya hazır hâle gelen tarla, ağaç ve hayvanlar.
  final Set<String> farmReady;

  /// Seansın sonundaki çiftlik; seans çiftliği ilerletmediyse boş.
  final FarmState? farm;

  /// Bu seansla ilk ağaç hediye geldi mi?
  final bool gift;
}

/// Seansları yazar ve her seans sonunda coin, XP, seri ve rozetleri
/// tek bir işlemde hesaplar.
class SessionRepository {
  SessionRepository(this._db, this._clock)
    : _farm = FarmRepository(_db, _clock);

  final AppDatabase _db;
  final Clock _clock;
  final FarmRepository _farm;

  Future<Session> start({
    required SessionMode mode,
    required String speciesId,
    int? plannedSeconds,
    String? tagId,
    int cycleIndex = 0,
    bool blockingUsed = false,
  }) async {
    final session = await _db
        .into(_db.sessions)
        .insertReturning(
          SessionsCompanion.insert(
            startedAt: _clock(),
            mode: mode,
            plannedSeconds: Value(plannedSeconds),
            status: SessionStatus.running,
            tagId: Value(tagId),
            speciesId: speciesId,
            cycleIndex: Value(cycleIndex),
            blockingUsed: Value(blockingUsed),
          ),
        );
    await _db.enqueueSync('sessions', session.id, 'insert');
    return session;
  }

  /// Uygulama açılınca yarım kalan seans.
  Future<Session?> running() =>
      (_db.select(_db.sessions)
            ..where((s) => s.status.equalsValue(SessionStatus.running))
            ..orderBy([(s) => OrderingTerm.desc(s.startedAt)])
            ..limit(1))
          .getSingleOrNull();

  Future<bool> hasAny() async {
    final row =
        await (_db.select(_db.sessions)
              ..where((s) => s.status.equalsValue(SessionStatus.running).not())
              ..limit(1))
            .getSingleOrNull();
    return row != null;
  }

  /// [from, to) aralığında başlayan bitmiş seanslar, başlangıç sırasıyla.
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

  /// Verilen aralıkta başlayan tamamlanmış seansların toplam odak süresi.
  /// Gece yarısını geçen seans başladığı güne yazılır; kuruyanlar sayılmaz.
  Stream<Duration> watchFocusBetween(DateTime from, DateTime to) {
    final (q, sum) = _focusQuery(from, to);
    return q.watchSingle().map((r) => Duration(seconds: r.read(sum) ?? 0));
  }

  /// Aynı toplamın tek seferlik okuması.
  Future<Duration> focusBetween(DateTime from, DateTime to) async {
    final (q, sum) = _focusQuery(from, to);
    final r = await q.getSingle();
    return Duration(seconds: r.read(sum) ?? 0);
  }

  (JoinedSelectStatement<HasResultSet, dynamic>, Expression<int>) _focusQuery(
    DateTime from,
    DateTime to,
  ) {
    final sum = _db.sessions.actualSeconds.sum();
    final q = _db.selectOnly(_db.sessions)
      ..addColumns([sum])
      ..where(
        _db.sessions.status.equalsValue(SessionStatus.completed) &
            _db.sessions.deletedAt.isNull() &
            _db.sessions.startedAt.isBiggerOrEqualValue(from) &
            _db.sessions.startedAt.isSmallerThanValue(to),
      );
    return (q, sum);
  }

  /// Hiç bitmiş seans var mı? (Boş durum metni için.)
  Stream<bool> watchHasAny() {
    final q = _db.select(_db.sessions)
      ..where((s) => s.status.equalsValue(SessionStatus.running).not())
      ..limit(1);
    return q.watch().map((rows) => rows.isNotEmpty);
  }

  /// Tamamlanan seans sayısı (giriş önerisi için).
  Future<int> completedCount() async {
    final rows = await (_db.select(
      _db.sessions,
    )..where((s) => s.status.equalsValue(SessionStatus.completed))).get();
    return rows.length;
  }

  /// Seans tamamlandı. Aynı seans ikinci kez bitirilirse hiçbir şey yazılmaz:
  /// coin, XP ve çiftlik bir kez ilerler.
  Future<SessionResult> complete(
    String id, {
    required Duration focused,
    bool completesCycle = false,
    bool isPro = false,
  }) {
    return _db.transaction(() async {
      final now = _clock();
      final s = await _byId(id);
      if (s.status != SessionStatus.running) return _alreadyEnded(s);
      final planted = plantsTree(planned: _planned(s), focused: focused);
      final firstToday = planted && !await _plantedOn(s.startedAt);
      final coins = coinsForSession(
        plantedTree: planted,
        completesCycle: completesCycle,
        firstTreeOfDay: firstToday,
        isPro: isPro,
      );
      final xp = xpForSession(focused: focused, withered: false);

      final updated = s.copyWith(
        status: SessionStatus.completed,
        endedAt: Value(now),
        actualSeconds: focused.inSeconds,
        coinsEarned: coins,
        updatedAt: now,
      );
      await _db.update(_db.sessions).replace(updated);
      await _db.enqueueSync('sessions', id, 'update');

      final p = await _db.select(_db.userProgress).getSingle();
      final oldLevel = levelForXp(p.xp);
      var streak = StreakState(
        current: p.currentStreak,
        best: p.bestStreak,
        freezes: p.streakFreezes,
        lastFocusDate: p.lastFocusDate,
      );
      if (planted) {
        streak = onTreePlanted(
          streak,
          s.startedAt,
          rule: isPro ? FreezeRule.pro : FreezeRule.free,
        );
      }
      final newXp = p.xp + xp;
      await _db
          .update(_db.userProgress)
          .replace(
            p.copyWith(
              coins: p.coins + coins,
              xp: newXp,
              currentStreak: streak.current,
              bestStreak: streak.best,
              streakFreezes: streak.freezes,
              lastFocusDate: Value(streak.lastFocusDate),
              updatedAt: now,
            ),
          );
      await _db.enqueueSync('user_progress', p.id, 'update');

      // Çiftlik yalnızca sayılan seansla ilerler (bkz. [plantsTree]).
      final farm = planted ? await _farm.advance(focused) : null;

      final newBadges = await _awardBadges(
        currentStreak: streak.current,
        completesCycle: completesCycle && planted,
      );
      final newLevel = levelForXp(newXp);
      return SessionResult(
        session: updated,
        plantedTree: planted,
        coins: coins,
        xp: xp,
        newLevel: newLevel > oldLevel ? newLevel : null,
        streak: streak.current,
        newBadges: newBadges,
        farmReady: farm?.ready ?? const {},
        farm: farm?.farm,
        gift: farm?.gift ?? false,
      );
    });
  }

  SessionResult _alreadyEnded(Session s) => SessionResult(
    session: s,
    plantedTree: _isTree(s),
    coins: s.coinsEarned,
    xp: xpForSession(
      focused: Duration(seconds: s.actualSeconds),
      withered: s.status == SessionStatus.withered,
    ),
  );

  /// Seans kurudu: coin ve XP yok, seri ve coin silinmez, çiftlik ilerlemez.
  Future<SessionResult> wither(String id, {required Duration focused}) {
    return _db.transaction(() async {
      final now = _clock();
      final s = await _byId(id);
      if (s.status != SessionStatus.running) return _alreadyEnded(s);
      final updated = s.copyWith(
        status: SessionStatus.withered,
        endedAt: Value(now),
        actualSeconds: focused.inSeconds,
        coinsEarned: 0,
        updatedAt: now,
      );
      await _db.update(_db.sessions).replace(updated);
      await _db.enqueueSync('sessions', id, 'update');
      return SessionResult(session: updated);
    });
  }

  Future<Session> _byId(String id) =>
      (_db.select(_db.sessions)..where((s) => s.id.equals(id))).getSingle();

  /// O gün (başlangıç gününe göre) daha önce ağaç dikildi mi?
  Future<bool> _plantedOn(DateTime day) async {
    final from = DateTime(day.year, day.month, day.day);
    final to = from.add(const Duration(days: 1));
    final rows =
        await (_db.select(_db.sessions)..where(
              (s) =>
                  s.status.equalsValue(SessionStatus.completed) &
                  s.deletedAt.isNull() &
                  s.startedAt.isBiggerOrEqualValue(from) &
                  s.startedAt.isSmallerThanValue(to),
            ))
            .get();
    return rows.any(_isTree);
  }

  static bool _isTree(Session s) =>
      s.status == SessionStatus.completed &&
      plantsTree(
        planned: _planned(s),
        focused: Duration(seconds: s.actualSeconds),
      );

  static Duration? _planned(Session s) => switch (s.plannedSeconds) {
    final n? => Duration(seconds: n),
    null => null,
  };

  Future<List<BadgeId>> _awardBadges({
    required int currentStreak,
    required bool completesCycle,
  }) async {
    final sessions =
        await (_db.select(_db.sessions)
              ..where(
                (s) =>
                    s.status.equalsValue(SessionStatus.running).not() &
                    s.deletedAt.isNull(),
              )
              ..orderBy([(s) => OrderingTerm.asc(s.startedAt)]))
            .get();

    var trees = 0, early = 0, night = 0, consecutive = 0;
    var longest = Duration.zero, total = Duration.zero;
    for (final s in sessions) {
      final focused = Duration(seconds: s.actualSeconds);
      if (s.status == SessionStatus.withered) {
        consecutive = 0;
        continue;
      }
      total += focused;
      if (focused > longest) longest = focused;
      if (!_isTree(s)) continue;
      trees++;
      consecutive++;
      final end = s.endedAt;
      if (end != null && isEarlyBirdTime(end)) early++;
      if (end != null && isNightOwlTime(end)) night++;
    }
    final unlocked = await (_db.select(
      _db.species,
    )..where((s) => s.isUnlocked)).get();
    final existing = await _db.select(_db.badges).get();
    final have = {for (final b in existing) b.id};
    final alreadyFullCycle = have.contains(BadgeId.fullCycle.id);

    final earned = earnedBadges(
      BadgeStats(
        treesPlanted: trees,
        earlyBirdSessions: early,
        nightOwlSessions: night,
        currentStreak: currentStreak,
        longestSession: longest,
        fullCycleCompleted: completesCycle || alreadyFullCycle,
        consecutiveCompleted: consecutive,
        totalFocus: total,
        unlockedSpecies: openBaseSpecies(unlocked.map((s) => s.id)),
      ),
    );
    final fresh = [
      for (final b in BadgeId.values)
        if (earned.contains(b) && !have.contains(b.id)) b,
    ];
    final now = _clock();
    for (final b in fresh) {
      await _db
          .into(_db.badges)
          .insert(BadgesCompanion.insert(id: b.id, earnedAt: now));
      await _db.enqueueSync('badges', b.id, 'insert');
    }
    return fresh;
  }
}

final sessionRepositoryProvider = Provider<SessionRepository>(
  (ref) => SessionRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(clockProvider),
  ),
);

/// Bugünün başlangıcı. Gece yarısı kendiliğinden yenilenir; telefon uyurken
/// zamanlayıcı durabildiği için uygulamaya dönünce de yenilenir (FocusGuard).
final todayProvider = Provider<DateTime>((ref) {
  final now = ref.watch(clockProvider)();
  final next = DateTime(now.year, now.month, now.day + 1);
  final timer = Timer(next.difference(now), ref.invalidateSelf);
  ref.onDispose(timer.cancel);
  return DateTime(now.year, now.month, now.day);
});

/// Bugünkü toplam odak süresi.
final todayFocusProvider = StreamProvider<Duration>((ref) {
  final from = ref.watch(todayProvider);
  return ref
      .watch(sessionRepositoryProvider)
      .watchFocusBetween(from, DateTime(from.year, from.month, from.day + 1));
});

/// Tarih aralığı: [from] dahil, [to] hariç.
typedef DateRange = ({DateTime from, DateTime to});

/// Aralıktaki bitmiş seanslar (İstatistik).
final sessionsInRangeProvider = StreamProvider.family<List<Session>, DateRange>(
  (ref, r) => ref.watch(sessionRepositoryProvider).watchSessions(r.from, r.to),
);

final hasSessionsProvider = StreamProvider<bool>(
  (ref) => ref.watch(sessionRepositoryProvider).watchHasAny(),
);
