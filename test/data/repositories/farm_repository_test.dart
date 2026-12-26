import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:fidan/core/rules/farm_rules.dart';
import 'package:fidan/core/rules/game_rules.dart';
import 'package:fidan/data/database/app_database.dart';
import 'package:fidan/data/repositories/farm_repository.dart';
import 'package:fidan/data/repositories/progress_repository.dart';
import 'package:fidan/data/repositories/session_repository.dart';
import 'package:fidan/features/farm/farm_editing.dart';
import 'package:fidan/features/farm/farm_model.dart';
import 'package:fidan/features/farm/farm_shop.dart';
import 'package:fidan/features/farm/farm_work.dart';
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
    expect(first.farmReady, {'field_1'});
    expect((await farm.watch().first).readyIds, isNot(contains('cow_1')));
    final second = await focus(15);
    expect(second.farmReady, {'cow_1'});
    expect((await farm.watch().first).readyIds, contains('cow_1'));
    // Toplanmasa da sonraki dakikalar boşa gitmez.
    final third = await focus(25);
    expect(third.farmReady, isEmpty);
    expect(await progress('cow_1'), 55 * 60);
  });

  test(
    'ilk seansın sonunda bir çam hediye gelir, sonra yenisi gelmez',
    () async {
      final first = await focus(25);
      expect(first.gift, isTrue);
      final tree = (await farm.watch().first).first(FarmThing.tree)!;
      expect((tree.id, tree.species, tree.seconds), ('tree_cam', 'cam', 0));
      expect((await focus(25)).gift, isFalse);
      final after = await farm.watch().first;
      expect(after.items.where((i) => i.thing == FarmThing.tree), hasLength(1));
      // Hediyeden sonraki seansla o da büyür.
      expect(await progress('tree_cam'), 25 * 60);
      // Depoya kaldırılan ağaç da sayılır.
      await farm.change((f) => f.store(f.first(FarmThing.tree)!));
      expect((await focus(25)).gift, isFalse);
    },
  );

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
      expect(p.coins, startingCoins + results.first.coins);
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

  group('toplama ve ekme', () {
    Future<int> coins() async =>
        (await db.select(db.userProgress).getSingle()).coins;

    test('hazır tarla iki kez biçilse de coin bir kez gelir', () async {
      await focus(15);
      final before = await coins();
      await Future.wait([
        farm.change((f) => f.reap('field_1')),
        farm.change((f) => f.reap('field_1')),
      ]);
      expect(await coins(), before + Crop.wheat.produce.coins);
      expect((await farm.watch().first).fields.single.crop, isNull);
      expect(await progress('field_1'), 0);
    });

    test('ekilen tohum kaydedilir ve sonraki seansta büyür', () async {
      await focus(15);
      await farm.change((f) => f.reap('field_1'));
      await farm.change((f) => f.sow('field_1', Crop.wheat));
      await focus(10);
      final field = (await farm.watch().first).fields.single;
      expect((field.crop, field.seconds), (Crop.wheat, 600));
    });

    test('hepsini topla: yalnızca hazır olanlar, Pro 2 kat', () async {
      await add('cow_1', 'cow');
      await add('hen_1', 'hen');
      await add('hen_2', 'hen');
      await focus(15);
      final before = await coins();
      await db.delete(db.syncQueue).go();
      await farm.change((f) => f.gatherAll(isPro: true));
      // Buğday 3, iki yumurta 1 + 1; inek daha yarı yolda.
      expect(await coins(), before + (3 + 2) * 2);
      expect(await progress('cow_1'), 15 * 60);
      expect(await progress('hen_1'), 0);
      expect((await farm.watch().first).fields.single.crop, Crop.wheat);
      final queue = await db.select(db.syncQueue).get();
      expect(
        queue.map((q) => q.recordId).toSet(),
        containsAll(['field_1', 'hen_1', 'hen_2']),
      );
      expect(queue.map((q) => q.recordId), isNot(contains('cow_1')));
      expect(queue.map((q) => q.targetTable), contains('user_progress'));
    });

    test('alınan süs, parsel ve yeni yer kaydedilir', () async {
      final p = await db.select(db.userProgress).getSingle();
      await db.update(db.userProgress).replace(p.copyWith(coins: 500, xp: 900));
      await farm.change((f) {
        final lamp = f.newItem(FarmThing.lantern);
        return f.buy(f.placeNear(lamp, const Offset(120, 620))!);
      });
      final parcel = FarmParcel.values.firstWhere((p) => p.name == 'left1');
      await farm.change((f) => f.buyParcel(parcel));
      final f = await farm.watch().first;
      expect(f.first(FarmThing.lantern)?.cell, isNotNull);
      expect(f.parcels, contains(parcel));
      expect(await coins(), 500 - FarmThing.lantern.price! - parcel.price);
    });
  });

  group('dükkân', () {
    FarmOffer offer(OfferKind kind, [int number = 1]) =>
        farmOffers.firstWhere((o) => o.kind == kind && o.number == number);

    Future<FarmState> buy(FarmOffer o) => farm.change((f) {
      final item = f.itemOf(o);
      return f.buyOffer(
        o,
        at: item == null ? null : f.placeNear(item, const Offset(300, 420)),
      );
    });

    Future<void> rich(int level) async {
      final p = await db.select(db.userProgress).getSingle();
      await db
          .update(db.userProgress)
          .replace(p.copyWith(coins: 9999, xp: totalXpForLevel(level)));
    }

    test('bina, hayvan ve kat kaydedilir; hayvan seansla ilerler', () async {
      await rich(9);
      await buy(offer(OfferKind.barn));
      await buy(offer(OfferKind.cow, 2));
      await buy(offer(OfferKind.barn, 2));
      await buy(offer(OfferKind.coop));
      final f = await farm.watch().first;
      expect((f.barnTier, f.coopTier), (2, 1));
      expect(f.cows.map((c) => c.id), ['cow_1', 'cow_2']);
      expect(f.hens.map((c) => c.id), ['hen_1']);
      expect(f.coins, 9999 - 80 - 90 - 400 - 15);
      await focus(30);
      expect(await progress('cow_2'), cowProduce.seconds);
      final queue = await db.select(db.syncQueue).get();
      expect(
        queue.map((q) => q.recordId),
        containsAll(['barn_1', 'cowPen_1', 'cow_1', 'cow_2', 'hen_1']),
      );
    });

    test('aynı anda iki kez alınan tavuk için bir kez ödenir', () async {
      await rich(2);
      await buy(offer(OfferKind.coop));
      await Future.wait([
        buy(offer(OfferKind.hen, 2)),
        buy(offer(OfferKind.hen, 2)),
      ]);
      final f = await farm.watch().first;
      expect((f.hens.length, f.coins), (2, 9999 - 15 - 10));
    });

    test('çiftlikten alınan ağaç odak ekranında da açılır', () async {
      await rich(10);
      for (final o in farmOffers) {
        if (o.kind == OfferKind.tree && !o.pro) await buy(o);
      }
      final open = await (db.select(
        db.species,
      )..where((s) => s.isUnlocked)).get();
      expect(open.length, baseSpecies.length);
      final badges = await db.select(db.badges).get();
      expect(badges.map((b) => b.id), [BadgeId.collector.id]);
    });

    test('odak ekranında açılan ağaç çiftliğe ücretsiz dikilir', () async {
      await rich(6);
      await ProgressRepository(db, () => now).unlockSpecies('zeytin');
      final before = (await farm.watch().first).coins;
      await buy(farmOffers.firstWhere((o) => o.species == 'zeytin'));
      final f = await farm.watch().first;
      expect(f.coins, before);
      expect(f.owned.trees, {'zeytin'});
    });
  });
}
