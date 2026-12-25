import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/rules/farm_rules.dart';
import '../../core/rules/game_rules.dart';
import '../../features/farm/farm_model.dart';
import '../../features/farm/farm_work.dart';
import '../../features/timer/focus_timer.dart';
import '../database/app_database.dart';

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
  List<FarmAnimal> animals(String kind) => [
    for (final r in of(kind)) FarmAnimal(r.id, r.progressSeconds),
  ];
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
            seconds: r.progressSeconds,
          ),
    ],
    cows: animals('cow'),
    barnTier: tier('barn'),
    hens: animals('hen'),
    coopTier: tier('henPen'),
    parcels: {
      FarmParcel.home,
      for (final r in of('parcel')) ?parcels[r.id.substring('parcel_'.length)],
    },
    level: levelForXp(xp),
    coins: coins,
  );
}

/// Çiftliği okur ve değiştirir.
class FarmRepository {
  FarmRepository(this._db, this._clock);

  final AppDatabase _db;
  final Clock _clock;

  SimpleSelectStatement<$FarmItemsTable, FarmItemRow> get _rows =>
      _db.select(_db.farmItems)
        ..where((r) => r.deletedAt.isNull())
        ..orderBy([
          (r) => OrderingTerm.asc(r.createdAt),
          (r) => OrderingTerm.asc(r.id),
        ]);

  Stream<FarmState> watch() =>
      _rows.join([crossJoin(_db.userProgress)]).watch().map((rows) {
        final p = rows.firstOrNull?.readTable(_db.userProgress);
        return farmFromRows(
          [for (final r in rows) r.readTable(_db.farmItems)],
          coins: p?.coins ?? 0,
          xp: p?.xp ?? 0,
        );
      });

  /// [change] kuralını veritabanındaki son duruma uygular ve yalnızca
  /// değişenleri yazar; aynı ürün iki kez toplanamaz. Yeni durumu döndürür.
  Future<FarmState> change(FarmState Function(FarmState) change) =>
      _db.transaction(() async {
        final rows = {for (final r in await _rows.get()) r.id: r};
        final progress = await _db.select(_db.userProgress).getSingle();
        final before = farmFromRows(
          rows.values.toList(),
          coins: progress.coins,
          xp: progress.xp,
        );
        final after = change(before);
        final now = _clock();

        for (final item in after.items) {
          final old = rows[item.id];
          if (old == null) {
            await _insert(
              FarmItemsCompanion.insert(
                id: item.id,
                kind: item.thing.name,
                crop: Value(item.crop?.name),
                species: Value(item.species),
                progressSeconds: Value(item.seconds),
                cellI: Value(item.cell?.$1),
                cellJ: Value(item.cell?.$2),
                flipped: Value(item.flipped),
              ),
            );
            continue;
          }
          await _update(
            old,
            old.copyWith(
              crop: Value(item.crop?.name),
              progressSeconds: item.seconds,
              cellI: Value(item.cell?.$1),
              cellJ: Value(item.cell?.$2),
              flipped: item.flipped,
            ),
            now,
          );
        }
        for (final a in [...after.cows, ...after.hens]) {
          final old = rows[a.id]!;
          await _update(old, old.copyWith(progressSeconds: a.seconds), now);
        }
        for (final p in after.parcels.difference(before.parcels)) {
          await _insert(
            FarmItemsCompanion.insert(id: 'parcel_${p.name}', kind: 'parcel'),
          );
        }
        if (after.coins != before.coins) {
          await _db
              .update(_db.userProgress)
              .replace(progress.copyWith(coins: after.coins, updatedAt: now));
          await _db.enqueueSync('user_progress', progress.id, 'update');
        }
        return after;
      });

  Future<void> _insert(FarmItemsCompanion row) async {
    await _db.into(_db.farmItems).insert(row);
    await _db.enqueueSync('farm_items', row.id.value, 'insert');
  }

  Future<void> _update(FarmItemRow old, FarmItemRow next, DateTime now) async {
    if (next == old) return;
    await _db.update(_db.farmItems).replace(next.copyWith(updatedAt: now));
    await _db.enqueueSync('farm_items', old.id, 'update');
  }

  /// Çiftlikteki bütün ürünler [focused] kadar ilerler. Yeni hazır olanların
  /// kimliklerini döndürür. Seans kaydıyla aynı işlem içinde çağrılır.
  Future<Set<String>> advance(Duration focused) async {
    var already = <String>{};
    final after = await change((farm) {
      already = farm.readyIds;
      return farm.grow(focused);
    });
    return after.readyIds.difference(already);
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
