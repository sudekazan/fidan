import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:fidan/core/rules/farm_rules.dart';
import 'package:fidan/data/database/app_database.dart';
import 'package:fidan/data/repositories/farm_repository.dart';
import 'package:fidan/data/repositories/session_repository.dart';
import 'package:fidan/features/farm/farm_editing.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late DateTime now;
  late SessionRepository sessions;
  late FarmRepository farm;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime(2026, 12, 25, 10);
    sessions = SessionRepository(db, () => now);
    farm = FarmRepository(db, () => now);
  });
  tearDown(() => db.close());

  Future<Session> start({SessionMode mode = SessionMode.pomodoro}) =>
      sessions.start(mode: mode, speciesId: starterSpeciesId);

  Future<SessionResult> focus(
    int minutes, {
    SessionMode mode = SessionMode.pomodoro,
  }) async {
    final s = await start(mode: mode);
    now = now.add(Duration(minutes: minutes));
    return sessions.complete(s.id, focused: Duration(minutes: minutes));
  }

  Future<void> add(String id, String kind, {bool placed = true}) => db
      .into(db.farmItems)
      .insert(
        FarmItemsCompanion.insert(
          id: id,
          kind: kind,
          cellI: Value(placed ? 2 : null),
          cellJ: Value(placed ? 3 : null),
        ),
      );

  Future<int> progress(String id) async => (await (db.select(
    db.farmItems,
  )..where((r) => r.id.equals(id))).getSingle()).progressSeconds;

  test(
    'başlangıç çiftliği: ev, pano, buğdaylı tarla; hepsi uygun yerde',
    () async {
      final f = await farm.watch().first;
      expect(
        f.items.map((i) => i.id),
        unorderedEquals(['house_1', 'board_1', 'field_1']),
      );
      expect(f.first(FarmThing.field)!.crop, Crop.wheat);
      expect(f.parcels, {FarmParcel.home});
      expect(f.level, 1);
      for (final i in f.items) {
        expect(f.fits(i), isTrue, reason: i.id);
      }
    },
  );

  test('15 dk + 15 dk = 1 süt', () async {
    await add('cow_1', 'cow');
    final first = await focus(15);
    expect(first.farmReady.map((r) => r.id), ['field_1']);
    expect((await farm.watch().first).milkReady, isFalse);
    final second = await focus(15);
    expect(second.farmReady.map((r) => r.id), ['cow_1']);
    expect((await farm.watch().first).milkReady, isTrue);
    // Toplanmadan yenisi başlamaz.
    final third = await focus(25);
    expect(third.farmReady, isEmpty);
    expect(await progress('cow_1'), cowProduce.seconds);
  });

  test('vazgeçilen seans çiftliği ilerletmez, eskisini silmez', () async {
    await add('cow_1', 'cow');
    await focus(15);
    final s = await start();
    now = now.add(const Duration(minutes: 14));
    final r = await sessions.wither(s.id, focused: const Duration(minutes: 14));
    expect(r.farmReady, isEmpty);
    expect(await progress('cow_1'), 15 * 60);
  });

  test('kronometrede 10 dakikanın altı çiftliğe yazılmaz', () async {
    await focus(9, mode: SessionMode.stopwatch);
    expect(await progress('field_1'), 0);
    await focus(10, mode: SessionMode.stopwatch);
    expect(await progress('field_1'), 600);
  });

  test(
    'boş tarla, süs ve depodaki ağaç ilerlemez; dikili ağaç ilerler',
    () async {
      await add('field_2', 'field');
      await add('lantern_1', 'lantern');
      await add('tree_cam', 'tree');
      await add('tree_mese', 'tree', placed: false);
      await focus(25);
      expect(await progress('field_2'), 0);
      expect(await progress('lantern_1'), 0);
      expect(await progress('tree_cam'), 25 * 60);
      expect(await progress('tree_mese'), 0);
    },
  );

  test(
    'aynı seans iki kez bitirilirse coin, XP ve çiftlik bir kez ilerler',
    () async {
      await add('cow_1', 'cow');
      final s = await start();
      now = now.add(const Duration(minutes: 10));
      const focused = Duration(minutes: 10);
      final results = await Future.wait([
        sessions.complete(s.id, focused: focused),
        sessions.complete(s.id, focused: focused),
      ]);
      final p = await db.select(db.userProgress).getSingle();
      expect(p.xp, 10);
      expect(p.coins, results.first.coins);
      expect(results.last.coins, results.first.coins);
      expect(await progress('cow_1'), 600);
      // Biten seans sonradan kurumaz.
      await sessions.wither(s.id, focused: focused);
      final saved = await db.select(db.sessions).getSingle();
      expect(saved.status, SessionStatus.completed);
    },
  );

  test('alınan parsel, kat ve depo haritaya yansır', () async {
    await add('parcel_left1', 'parcel');
    await add('fence_1', 'fence', placed: false);
    await db
        .into(db.farmItems)
        .insert(
          FarmItemsCompanion.insert(
            id: 'barn_1',
            kind: 'barn',
            tier: const Value(2),
          ),
        );
    final f = await farm.watch().first;
    expect(f.parcels, {FarmParcel.home, FarmParcel.left1});
    expect(f.barnTier, 2);
    expect(f.stored.map((i) => i.id), contains('fence_1'));
  });
}
