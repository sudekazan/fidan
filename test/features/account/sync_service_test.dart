import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:fidan/core/rules/game_rules.dart';
import 'package:fidan/data/database/app_database.dart';
import 'package:fidan/features/account/sync_service.dart';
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
}
