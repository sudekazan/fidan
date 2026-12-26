import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:fidan/core/rules/farm_rules.dart';
import 'package:fidan/core/rules/game_rules.dart';
import 'package:fidan/data/database/app_database.dart';
import 'package:fidan/data/repositories/farm_repository.dart';
import 'package:fidan/data/repositories/session_repository.dart';
import 'package:fidan/features/account/sync_service.dart';
import 'package:fidan/features/farm/farm_editing.dart';
import 'package:fidan/features/farm/farm_layout.dart';
import 'package:fidan/features/farm/farm_model.dart';
import 'package:fidan/features/farm/farm_shop.dart';
import 'package:fidan/features/farm/farm_work.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_server.dart';

class Device {
  Device(this.db, this.prefs, this.sync);
  final AppDatabase db;
  final SharedPreferences prefs;
  final SyncService sync;
}

void main() {
  late FakeServer server;
  var clock = DateTime(2026, 12, 20, 10);

  setUp(() {
    server = FakeServer();
    clock = DateTime(2026, 12, 20, 10);
  });

  Future<Device> device() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    return Device(db, prefs, SyncService(db, server, prefs, () => clock));
  }

  test('ilk girişte cihazdaki her şey yüklenir, ikinci cihaz alır', () async {
    final a = await device();
    final tag = await a.db
        .into(a.db.tags)
        .insertReturning(TagsCompanion.insert(name: 'Ders', colorIndex: 0));
    await a.db
        .into(a.db.sessions)
        .insert(
          SessionsCompanion.insert(
            startedAt: DateTime(2026, 12, 20, 9),
            mode: SessionMode.pomodoro,
            status: SessionStatus.completed,
            speciesId: 'cam',
            tagId: Value(tag.id),
            actualSeconds: const Value(1500),
          ),
        );
    final pa = await a.db.select(a.db.userProgress).getSingle();
    await a.db
        .update(a.db.userProgress)
        .replace(pa.copyWith(coins: 50, updatedAt: DateTime(2026, 12, 20, 9)));
    await a.db.enqueueSync('user_progress', pa.id, 'update');

    await a.sync.sync();
    expect(server.rows.keys, contains('user_progress/progress'));
    expect(
      server.rows.keys.where((k) => k.startsWith('species/')),
      hasLength(speciesCatalog.length),
    );
    expect(await a.db.select(a.db.syncQueue).get(), isEmpty);
    expect(a.sync.lastBackupAt, clock);

    // İkinci cihaz: yeni kurulum, ilk senkron.
    clock = DateTime(2026, 12, 21, 8);
    final b = await device();
    await b.sync.sync();
    final pb = await b.db.select(b.db.userProgress).getSingle();
    expect(
      pb.coins,
      50,
      reason: 'dokunulmamış ilk kurulum satırı sunucudakine bırakılır',
    );
    expect(pb.id, isNot(pa.id), reason: 'yereldeki kimlik korunur');
    expect((await b.db.select(b.db.tags).get()).single.name, 'Ders');
    expect((await b.db.select(b.db.sessions).get()).single.tagId, tag.id);
  });

  test(
    'değişiklik diğer cihaza geçer; eski değişiklik yenisini ezmez',
    () async {
      final a = await device();
      final tag = await a.db
          .into(a.db.tags)
          .insertReturning(TagsCompanion.insert(name: 'Ders', colorIndex: 0));
      await a.sync.sync();
      final b = await device();
      await b.sync.sync();

      // B adı değiştirir (daha yeni).
      final tb = (await b.db.select(b.db.tags).get()).single;
      await b.db
          .update(b.db.tags)
          .replace(tb.copyWith(name: 'Okuma', updatedAt: DateTime(2030, 1, 2)));
      await b.db.enqueueSync('tags', tb.id, 'update');
      await b.sync.sync();

      // A da daha eski bir zamanda değiştirmiş.
      final ta = (await a.db.select(a.db.tags).get()).single;
      await a.db
          .update(a.db.tags)
          .replace(ta.copyWith(name: 'Eski', updatedAt: DateTime(2030, 1, 1)));
      await a.db
          .into(a.db.syncQueue)
          .insert(
            SyncQueueCompanion.insert(
              targetTable: 'tags',
              recordId: tag.id,
              operation: 'update',
              createdAt: Value(DateTime(2030, 1, 1)),
            ),
          );
      await a.sync.sync();

      expect((await a.db.select(a.db.tags).get()).single.name, 'Okuma');
      expect(server.rows['tags/${tag.id}']!['data']['name'], 'Okuma');
    },
  );

  test('forget sonrası imleç sıfırlanır', () async {
    final a = await device();
    await a.sync.sync();
    expect(a.sync.lastBackupAt, isNotNull);
    await a.sync.forget();
    expect(a.sync.lastBackupAt, isNull);
  });

  group('Çiftlik', () {
    /// Seviyesi ve coin'i bol bir kullanıcı.
    Future<void> rich(Device d, {int xp = 6000, int coins = 5000}) async {
      final p = await d.db.select(d.db.userProgress).getSingle();
      await d.db
          .update(d.db.userProgress)
          .replace(p.copyWith(xp: xp, coins: coins, updatedAt: clock));
      await d.db.enqueueSync('user_progress', p.id, 'update');
    }

    FarmRepository farmOf(Device d) => FarmRepository(d.db, () => clock);
    Future<FarmState> read(Device d) => farmOf(d).change((f) => f);

    /// Satır satır karşılaştırmak için (zaman damgaları hariç).
    Future<List<Object?>> rowsOf(Device d) async {
      final rows = await d.db.select(d.db.farmItems).get();
      return [
        for (final r in rows..sort((a, b) => a.id.compareTo(b.id)))
          (
            r.id,
            r.kind,
            r.tier,
            r.crop,
            r.species,
            r.progressSeconds,
            r.cellI,
            r.cellJ,
            r.flipped,
          ),
      ];
    }

    /// Ahır, inek, ağaç, süs, depo ve parsel alır; 10 dakika büyütür.
    Future<void> play(Device d) async {
      final farm = farmOf(d);
      FarmState offer(FarmState f, OfferKind kind, {String? species}) {
        // Dükkânda bu türden sıradaki satır.
        final o = farmOffers.firstWhere(
          (o) =>
              o.kind == kind &&
              (species == null || o.species == species) &&
              f.lockOfOffer(o) == null,
        );
        final item = f.itemOf(o);
        return f.buyOffer(
          o,
          at: item == null ? null : f.placeNear(item, FarmLayout.home),
        );
      }

      // Başlangıçtaki buğday biçilir, yerine üzüm ekilir.
      await farm.advance(const Duration(minutes: 15));
      await farm.change((f) => f.reap('field_1').sow('field_1', Crop.grape));
      await farm.change((f) => offer(f, OfferKind.barn));
      await farm.change((f) => offer(f, OfferKind.cow));
      await farm.change((f) => offer(f, OfferKind.tree, species: 'zeytin'));
      await farm.change(
        (f) => f.buy(
          f.placeNear(f.newItem(FarmThing.bench), FarmLayout.home)!.flip(),
        ),
      );
      await farm.change((f) => f.put(f.newItem(FarmThing.lantern)));
      await farm.change((f) => f.buyParcel(FarmParcel.left1));
      await farm.advance(const Duration(minutes: 10));
    }

    test('uygulama silinip yeniden kurulunca aynen geri gelir', () async {
      final a = await device();
      await rich(a);
      await play(a);
      final before = await read(a);
      expect(before.cows, isNotEmpty);
      expect(before.parcels, contains(FarmParcel.left1));
      expect(before.stored.map((i) => i.thing), [FarmThing.lantern]);
      await a.sync.sync();

      clock = DateTime(2027, 1, 3);
      final b = await device();
      expect(await b.sync.sync(), isTrue, reason: 'yedek geri geldi');
      expect(await rowsOf(b), await rowsOf(a));
      final after = await read(b);
      expect((after.coins, after.level), (before.coins, before.level));
      expect(after.openSpecies, before.openSpecies);
      expect(after.cows.length, before.cows.length);

      // Geri gelen çiftlik oynanır ve değişiklik öbür cihaza geçer.
      clock = DateTime(2027, 1, 4);
      await farmOf(b).advance(const Duration(minutes: 50));
      await b.sync.sync();
      expect(await a.sync.sync(), isFalse);
      expect(await rowsOf(a), await rowsOf(b));
      expect((await read(a)).fields.single.ready, isTrue);
    });

    test('girişten önce yapılan seans yedekteki çiftliği ezmez', () async {
      final a = await device();
      await rich(a);
      await play(a);
      await a.sync.sync();
      final saved = await read(a);

      clock = DateTime.now().add(const Duration(days: 1));
      final b = await device();
      final sessions = SessionRepository(b.db, () => clock);
      final started = await sessions.start(
        mode: SessionMode.pomodoro,
        speciesId: 'cam',
        plannedSeconds: 1500,
      );
      await sessions.complete(
        started.id,
        focused: const Duration(minutes: 25),
        completesCycle: false,
      );
      expect((await read(b)).fields.single.ready, isTrue);

      expect(await b.sync.sync(), isTrue);
      final merged = await read(b);
      expect((merged.coins, merged.level), (saved.coins, saved.level));
      expect(merged.fields.single.crop, Crop.grape);
      // Seans geçmişte kalır.
      expect(await b.db.select(b.db.sessions).get(), hasLength(1));
      await a.sync.sync();
      expect((await read(a)).coins, saved.coins);
    });

    test('bu cihaz ilerideyse onun çiftliği kalır', () async {
      final old = await device();
      await rich(old, xp: 60, coins: 7);
      await farmOf(old).change((f) => f.sow('field_1', Crop.wheat));
      await old.sync.sync();

      final b = await device();
      await rich(b);
      await play(b);
      final mine = await read(b);
      // Eski telefondaki kayıt daha yeni tarihli olsa bile.
      for (final row in server.rows.values) {
        row['updatedAt'] = DateTime(2030).toUtc().toIso8601String();
      }
      expect(await b.sync.sync(), isFalse);
      expect((await read(b)).coins, mine.coins);
      expect((await read(b)).fields.single.crop, Crop.grape);
      await old.sync.sync();
      expect((await read(old)).coins, mine.coins);
      expect((await read(old)).fields.single.crop, Crop.grape);
    });

    test('önceden giriş yapmış cihaz çiftliğini bir kez gönderir', () async {
      final a = await device();
      await rich(a);
      await play(a);
      await a.sync.sync();
      // Eski sürüm: çiftlik gitmemiş, sırası silinmiş, tablo listesi yok.
      server.rows.removeWhere((k, _) => k.startsWith('farm_items/'));
      await a.prefs.remove('sync.tables');

      await a.sync.sync();
      final sent = server.rows.keys.where((k) => k.startsWith('farm_items/'));
      expect(sent, hasLength((await a.db.select(a.db.farmItems).get()).length));
      final pushes = server.pushes;
      await a.sync.sync();
      expect(server.pushes, pushes, reason: 'ikinci kez gönderilmez');
    });

    test('ilk gönderme yarıda kalırsa sonra hepsi yeniden gider', () async {
      final a = await device();
      await rich(a);
      await play(a);
      server.offline = true;
      await expectLater(a.sync.sync(), throwsStateError);
      expect(a.sync.lastBackupAt, isNull);
      server.offline = false;
      await a.sync.sync();
      expect(server.rows.keys, contains('farm_items/cow_1'));
      expect(server.rows.keys, contains('farm_items/house_1'));
    });

    test('iki cihazda aynı yere konanlar üst üste kalmaz', () async {
      final a = await device();
      final b = await device();
      for (final d in [a, b]) {
        await rich(d);
        await d.sync.sync();
      }
      // İkisi de çevrimdışıyken aynı yere farklı süs koyar.
      Future<void> place(Device d, FarmThing thing) => farmOf(
        d,
      ).change((f) => f.buy(f.placeNear(f.newItem(thing), FarmLayout.home)!));
      await place(a, FarmThing.bench);
      await place(b, FarmThing.lantern);
      await a.sync.sync();
      await b.sync.sync();
      final farm = await read(b);
      expect(
        farm.items.map((i) => i.id),
        containsAll(['bench_1', 'lantern_1']),
      );
      expect(farm.stored, hasLength(1));
      expect(farm.placed.every(farm.fits), isTrue);
      expect(farm.settled(), same(farm));
      await a.sync.sync();
      expect(await rowsOf(a), await rowsOf(b));
    });
  });
}
