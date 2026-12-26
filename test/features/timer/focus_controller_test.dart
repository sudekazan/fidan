import 'package:drift/native.dart';
import 'package:fidan/core/blocking/app_blocking.dart';
import 'package:fidan/core/notifications/notifications.dart';
import 'package:fidan/core/settings/settings.dart';
import 'package:fidan/data/database/app_database.dart';
import 'package:fidan/data/repositories/session_repository.dart';
import 'package:fidan/features/timer/focus_controller.dart';
import 'package:fidan/features/timer/focus_timer.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_blocking.dart';
import '../../helpers/fake_notifications.dart';

void main() {
  late DateTime now;
  late FakeNotifications notes;
  late FakeBlocking blocking;
  late AppDatabase db;
  late SharedPreferences prefs;

  Future<ProviderContainer> make({
    Map<String, Object> values = const {},
  }) async {
    SharedPreferences.setMockInitialValues(values);
    prefs = await SharedPreferences.getInstance();
    final c = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appDatabaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(() => now),
        focusNotificationsProvider.overrideWithValue(notes),
        appBlockingProvider.overrideWithValue(blocking),
        blockingAvailableProvider.overrideWithValue(true),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  setUp(() {
    notes = FakeNotifications();
    blocking = FakeBlocking();
    now = DateTime(2026, 12, 21, 10);
    db = AppDatabase(NativeDatabase.memory());
  });
  tearDown(() => db.close());

  FocusController ctrl(ProviderContainer c) =>
      c.read(focusControllerProvider.notifier);
  FocusState st(ProviderContainer c) => c.read(focusControllerProvider);

  test('25 dk odak: süre dolunca tamamlanır, döngü ilerler', () async {
    final c = await make();
    await ctrl(c).start();
    expect(st(c).phase, FocusPhase.focusing);
    now = now.add(const Duration(minutes: 24, seconds: 59));
    await ctrl(c).tick();
    expect(st(c).phase, FocusPhase.focusing);
    now = now.add(const Duration(seconds: 1));
    await ctrl(c).tick();
    expect(st(c).phase, FocusPhase.completed);
    expect(st(c).result!.coins, 1);
    expect(st(c).cyclePosition, 1);
    expect(st(c).isLongBreak, isFalse);
  });

  test('süre dolunca üst üste gelen çağrılar seansı bir kez bitirir', () async {
    final c = await make();
    await ctrl(c).start();
    now = now.add(const Duration(minutes: 25));
    await Future.wait([ctrl(c).tick(), ctrl(c).tick(), ctrl(c).wither()]);
    expect(st(c).phase, FocusPhase.completed);
    expect(st(c).cyclePosition, 1);
    expect(st(c).result!.coins, 1);
    final p = await db.select(db.userProgress).getSingle();
    expect((p.coins, p.xp), (6, 25));
  });

  test('4. odaktan sonra uzun mola ve döngü başa döner', () async {
    final c = await make();
    for (var i = 0; i < 4; i++) {
      await ctrl(c).start();
      now = now.add(const Duration(minutes: 25));
      await ctrl(c).tick();
      if (i < 3) await ctrl(c).backToIdle();
    }
    expect(st(c).isLongBreak, isTrue);
    expect(st(c).cyclePosition, 0);
    await ctrl(c).startBreak();
    expect(st(c).timer!.plannedDuration, const Duration(minutes: 15));
  });

  test('kısa mola 5 dk; molada bitince odak ekranına dönülür', () async {
    final c = await make();
    await ctrl(c).start();
    now = now.add(const Duration(minutes: 25));
    await ctrl(c).tick();
    await ctrl(c).startBreak();
    expect(st(c).phase, FocusPhase.onBreak);
    expect(st(c).timer!.plannedDuration, const Duration(minutes: 5));
    await ctrl(c).backToIdle();
    expect(st(c).phase, FocusPhase.idle);
  });

  test('vazgeçince ağaç kurur ve döngü sıfırlanır', () async {
    final c = await make();
    await ctrl(c).start();
    now = now.add(const Duration(minutes: 25));
    await ctrl(c).tick();
    await ctrl(c).backToIdle();
    await ctrl(c).start();
    now = now.add(const Duration(minutes: 3));
    await ctrl(c).wither();
    expect(st(c).phase, FocusPhase.withered);
    expect(st(c).cyclePosition, 0);
    expect(st(c).result!.session.status, SessionStatus.withered);
  });

  test('kronometre Bitir ile biter', () async {
    final c = await make(values: {'stopwatchMode': true});
    await ctrl(c).start();
    expect(st(c).isStopwatch, isTrue);
    now = now.add(const Duration(minutes: 12));
    await ctrl(c).tick();
    expect(st(c).phase, FocusPhase.focusing);
    await ctrl(c).finish();
    expect(st(c).phase, FocusPhase.completed);
    expect(st(c).result!.plantedTree, isTrue);
    expect(st(c).cyclePosition, 0);
  });

  testWidgets('gece yarısı "bugün" yenilenir', (tester) async {
    var clock = DateTime(2026, 12, 21, 23, 50);
    final c = ProviderContainer(
      overrides: [clockProvider.overrideWithValue(() => clock)],
    );
    addTearDown(c.dispose);
    c.listen(todayProvider, (_, _) {});
    expect(c.read(todayProvider), DateTime(2026, 12, 21));
    clock = DateTime(2026, 12, 22);
    await tester.pump(const Duration(minutes: 10));
    expect(c.read(todayProvider), DateTime(2026, 12, 22));
    c.dispose();
  });

  test('erken bitirince geçen süre sayılır, döngü ilerlemez', () async {
    final c = await make();
    await ctrl(c).start();
    now = now.add(const Duration(minutes: 20));
    await ctrl(c).finish();
    expect(st(c).phase, FocusPhase.completed);
    expect(st(c).cyclePosition, 0);
    expect(st(c).isLongBreak, isFalse);
    final r = st(c).result!;
    expect(r.session.status, SessionStatus.completed);
    expect(r.session.actualSeconds, 20 * 60);
    expect((r.plantedTree, r.xp, r.streak), (true, 20, 1));
  });

  test('10 dakikadan önce bitirince yalnızca istatistiğe yazılır', () async {
    final c = await make();
    await ctrl(c).start();
    now = now.add(const Duration(minutes: 9));
    await ctrl(c).finish();
    final r = st(c).result!;
    expect(r.session.status, SessionStatus.completed);
    expect((r.plantedTree, r.farm, r.coins, r.gift), (false, null, 0, false));
    expect(r.xp, 9);
  });

  test('arama sırasında sayaç durur', () async {
    final c = await make();
    await ctrl(c).start();
    now = now.add(const Duration(minutes: 10));
    await ctrl(c).pause();
    now = now.add(const Duration(minutes: 5));
    await ctrl(c).resume();
    now = now.add(const Duration(minutes: 14, seconds: 59));
    await ctrl(c).tick();
    expect(st(c).phase, FocusPhase.focusing);
    now = now.add(const Duration(seconds: 1));
    await ctrl(c).tick();
    expect(st(c).phase, FocusPhase.completed);
    expect(st(c).result!.session.actualSeconds, 1500);
  });

  test('uygulama yeniden açılınca seans kaldığı yerden sürer', () async {
    final c1 = await make();
    await ctrl(c1).start();
    now = now.add(const Duration(minutes: 10));
    await ctrl(c1).pause();
    now = now.add(const Duration(minutes: 2));
    c1.dispose();

    // Yeni süreç: aynı veritabanı ve ayarlar.
    final c2 = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appDatabaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(() => now),
        focusNotificationsProvider.overrideWithValue(notes),
      ],
    );
    addTearDown(c2.dispose);
    await ctrl(c2).restore();
    expect(st(c2).phase, FocusPhase.focusing);
    expect(st(c2).timer!.isPaused, isTrue);
    expect(st(c2).timer!.remaining(now), const Duration(minutes: 15));
  });

  test('kapalıyken süre dolduysa açılışta tamamlanır', () async {
    final c1 = await make();
    await ctrl(c1).start();
    c1.dispose();
    now = now.add(const Duration(minutes: 40));
    final c2 = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appDatabaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(() => now),
        focusNotificationsProvider.overrideWithValue(notes),
      ],
    );
    addTearDown(c2.dispose);
    await ctrl(c2).restore();
    expect(st(c2).phase, FocusPhase.completed);
    expect(st(c2).result!.session.actualSeconds, 1500);
  });

  test('mola da uygulama yeniden açılınca geri gelir', () async {
    final c1 = await make();
    await ctrl(c1).start();
    now = now.add(const Duration(minutes: 25));
    await ctrl(c1).tick();
    await ctrl(c1).startBreak();
    c1.dispose();
    now = now.add(const Duration(minutes: 2));
    final c2 = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appDatabaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(() => now),
        focusNotificationsProvider.overrideWithValue(notes),
      ],
    );
    addTearDown(c2.dispose);
    await ctrl(c2).restore();
    expect(st(c2).phase, FocusPhase.onBreak);
    expect(st(c2).timer!.remaining(now), const Duration(minutes: 3));
  });

  test('rastgele ağaç: açık türlerden biri dikilir', () async {
    final c = await make(values: {'speciesId': randomSpecies});
    await ctrl(c).start();
    expect(st(c).session!.speciesId, starterSpeciesId);
  });

  group('Uygulamadan çıkmak serbesttir', () {
    test('uzun süre dışarıda kalınca seans sürer', () async {
      final c = await make();
      await ctrl(c).start();
      now = now.add(const Duration(minutes: 20));
      await ctrl(c).tick();
      expect(st(c).phase, FocusPhase.focusing);
      expect(st(c).timer!.remaining(now), const Duration(minutes: 5));
    });

    test('dışarıdayken süre dolarsa dönünce tamamlanır', () async {
      final c = await make();
      await ctrl(c).start();
      now = now.add(const Duration(hours: 2));
      await ctrl(c).tick();
      expect(st(c).phase, FocusPhase.completed);
      expect(st(c).result!.session.actualSeconds, 25 * 60);
    });

    for (final (away, phase) in [
      (const Duration(minutes: 2), FocusPhase.focusing),
      (const Duration(minutes: 40), FocusPhase.completed),
    ]) {
      test('uygulama kapanıp ${away.inMinutes} dk sonra açılınca: '
          '${phase.name}', () async {
        final c1 = await make();
        await ctrl(c1).start();
        c1.dispose();
        now = now.add(away);
        final c2 = ProviderContainer(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            appDatabaseProvider.overrideWithValue(db),
            clockProvider.overrideWithValue(() => now),
            focusNotificationsProvider.overrideWithValue(notes),
            appBlockingProvider.overrideWithValue(blocking),
            blockingAvailableProvider.overrideWithValue(true),
          ],
        );
        addTearDown(c2.dispose);
        await ctrl(c2).restore();
        expect(st(c2).phase, phase);
      });
    }

    test('arama sırasında sayaç durur', () async {
      final c = await make();
      await ctrl(c).start();
      now = now.add(const Duration(minutes: 5));
      await ctrl(c).pause();
      now = now.add(const Duration(minutes: 4));
      await ctrl(c).resume();
      expect(st(c).phase, FocusPhase.focusing);
      expect(st(c).timer!.remaining(now), const Duration(minutes: 20));
    });
  });

  group('Bildirimler', () {
    test(
      'başlayınca bitiş bildirimi planlanır, vazgeçince iptal edilir',
      () async {
        final c = await make();
        await ctrl(c).start();
        expect(notes.focusDoneAt, DateTime(2026, 12, 21, 10, 25));
        await ctrl(c).wither();
        expect(notes.focusDoneAt, isNull);
      },
    );

    test('aramada bitiş bildirimi kayar', () async {
      final c = await make();
      await ctrl(c).start();
      now = now.add(const Duration(minutes: 5));
      await ctrl(c).pause();
      expect(notes.focusDoneAt, isNull);
      now = now.add(const Duration(minutes: 3));
      await ctrl(c).resume();
      expect(notes.focusDoneAt, DateTime(2026, 12, 21, 10, 28));
    });

    test('kronometrede bitiş bildirimi yok', () async {
      final c = await make(values: {'stopwatchMode': true});
      await ctrl(c).start();
      expect(notes.calls, isNot(contains('focusDone')));
    });

    test(
      'tamamlanınca hatırlatmalar yeniden planlanır, mola bildirimi kurulur',
      () async {
        final c = await make();
        await ctrl(c).start();
        now = now.add(const Duration(minutes: 25));
        await ctrl(c).tick();
        expect(notes.calls.any((e) => e.startsWith('reminders:')), isTrue);
        await ctrl(c).startBreak();
        expect(notes.calls.last, 'breakDone');
        await ctrl(c).backToIdle();
        expect(notes.calls.last, 'cancelBreakDone');
      },
    );
  });

  group('uygulama engelleme', () {
    test(
      'seans başlayınca kalkan bitiş zamanına kadar açılır, bitince kalkar',
      () async {
        final c = await make();
        await ctrl(c).start();
        expect(blocking.shieldUntil, now.add(const Duration(minutes: 25)));
        expect(st(c).session!.blockingUsed, isTrue);
        now = now.add(const Duration(minutes: 25));
        await ctrl(c).tick();
        expect(st(c).phase, FocusPhase.completed);
        expect(blocking.shieldOn, isFalse);
      },
    );

    test('vazgeçince kalkan kalkar', () async {
      final c = await make();
      await ctrl(c).start();
      await ctrl(c).wither();
      expect(blocking.shieldOn, isFalse);
    });

    test('mod kapalıysa kalkan açılmaz', () async {
      final c = await make(values: {'blockDuringFocus': false});
      await ctrl(c).start();
      expect(blocking.shieldOn, isFalse);
      expect(st(c).session!.blockingUsed, isFalse);
    });

    test('kronometrede kalkan en geç 4 saat sonra kalkar', () async {
      final c = await make(values: {'stopwatchMode': true});
      await ctrl(c).start();
      expect(blocking.shieldUntil, now.add(stopwatchShieldLimit));
    });

    test('açılışta süren seans yoksa kalmış kalkan kaldırılır', () async {
      blocking.shieldUntil = now.add(const Duration(minutes: 5));
      final c = await make();
      await ctrl(c).restore();
      expect(blocking.shieldOn, isFalse);
    });

    test('uygulama kapalıyken süre dolduysa açılışta kalkan kalkar', () async {
      final c = await make();
      await ctrl(c).start();
      now = now.add(const Duration(minutes: 40));
      final c2 = await make(values: {});
      await ctrl(c2).restore();
      await ctrl(c2).tick();
      expect(st(c2).phase, isNot(FocusPhase.focusing));
      expect(blocking.shieldOn, isFalse);
    });
  });
}
