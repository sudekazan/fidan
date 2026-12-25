import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/rules/farm_rules.dart';
import '../../core/rules/game_rules.dart';
import '../../features/farm/farm_model.dart';
import '../../features/timer/focus_timer.dart';
import '../database/app_database.dart';

/// Satırın ürettiği; üretici değilse, tarla boşsa ya da ağaç depodaysa null.
Produce? produceOf(FarmItemRow row) => switch (row.kind) {
  'field' => Crop.values.asNameMap()[row.crop]?.produce,
  'hen' => henProduce,
  'cow' => cowProduce,
  'tree' when row.cellI != null => treeProduce,
  _ => null,
};

/// Ürün toplanmayı bekliyor mu?
bool isReady(FarmItemRow row) {
  final produce = produceOf(row);
  return produce != null && row.progressSeconds >= produce.seconds;
}

/// Çiftlik satırlarını haritanın çizeceği duruma çevirir.
FarmState farmFromRows(
  List<FarmItemRow> rows, {
  required int coins,
  required int xp,
}) {
  final things = FarmThing.values.asNameMap();
  final parcels = FarmParcel.values.asNameMap();
  final live = rows.where((r) => r.deletedAt == null).toList();
  Iterable<FarmItemRow> of(String kind) => live.where((r) => r.kind == kind);
  int tier(String kind) => of(kind).firstOrNull?.tier ?? 0;
  return FarmState(
    items: [
      for (final r in live)
        if (things[r.kind] case final thing?)
          FarmItem(
            id: r.id,
            thing: thing,
            cell: r.cellI == null || r.cellJ == null
                ? null
                : (r.cellI!, r.cellJ!),
            flipped: r.flipped,
            species: r.species,
            crop: Crop.values.asNameMap()[r.crop],
            growth: switch (produceOf(r)) {
              final p? => r.progressSeconds / p.seconds,
              null => 0,
            },
          ),
    ],
    cows: of('cow').length,
    barnTier: tier('barn'),
    milkReady: of('cow').any(isReady),
    hens: of('hen').length,
    coopTier: tier('henPen'),
    eggsReady: of('hen').any(isReady),
    parcels: {
      FarmParcel.home,
      for (final r in of('parcel')) ?parcels[r.id.substring('parcel_'.length)],
    },
    level: levelForXp(xp),
    coins: coins,
  );
}

/// Çiftliği okur ve ilerletir.
class FarmRepository {
  FarmRepository(this._db, this._clock);

  final AppDatabase _db;
  final Clock _clock;

  Stream<FarmState> watch() {
    final q = _db.select(_db.farmItems).join([crossJoin(_db.userProgress)])
      ..orderBy([
        OrderingTerm.asc(_db.farmItems.createdAt),
        OrderingTerm.asc(_db.farmItems.id),
      ]);
    return q.watch().map((rows) {
      final p = rows.firstOrNull?.readTable(_db.userProgress);
      return farmFromRows(
        [for (final r in rows) r.readTable(_db.farmItems)],
        coins: p?.coins ?? 0,
        xp: p?.xp ?? 0,
      );
    });
  }

  /// Çiftlikteki bütün ürünler [focused] kadar ilerler. Yeni hazır olanları
  /// döndürür. Seans kaydıyla aynı işlem içinde çağrılır.
  Future<List<FarmItemRow>> advance(Duration focused) async {
    final now = _clock();
    final rows = await (_db.select(
      _db.farmItems,
    )..where((r) => r.deletedAt.isNull())).get();
    final ready = <FarmItemRow>[];
    for (final row in rows) {
      final produce = produceOf(row);
      if (produce == null) continue;
      final next = growSeconds(row.progressSeconds, focused.inSeconds, produce);
      if (next == row.progressSeconds) continue;
      final grown = row.copyWith(progressSeconds: next, updatedAt: now);
      await _db.update(_db.farmItems).replace(grown);
      await _db.enqueueSync('farm_items', row.id, 'update');
      if (isReady(grown)) ready.add(grown);
    }
    return ready;
  }
}

final farmRepositoryProvider = Provider<FarmRepository>(
  (ref) =>
      FarmRepository(ref.watch(appDatabaseProvider), ref.watch(clockProvider)),
);

/// Kullanıcının çiftliği.
final farmProvider = StreamProvider<FarmState>(
  (ref) => ref.watch(farmRepositoryProvider).watch(),
);
