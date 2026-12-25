import 'package:drift/native.dart';
import 'package:fidan/core/blocking/app_blocking.dart';
import 'package:fidan/core/notifications/notifications.dart';
import 'package:fidan/core/settings/settings.dart';
import 'package:fidan/data/database/app_database.dart';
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
    expect(st(c).result!.coins, 6);
    expect(st(c).cyclePosition, 1);
    expect(st(c).isLongBreak, isFalse);
  });

  test('süre dolunca üst üste gelen çağrılar seansı bir kez bitirir', () async {
    final c = await make();
    await ctrl(c).start();
    now = now.add(const Duration(minutes: 25));
    await Future.wait([
      ctrl(c).tick(),
      ctrl(c).tick(),
      ctrl(c).wither(WitherReason.gaveUp),
    ]);
    expect(st(c).phase, FocusPhase.completed);
    expect(st(c).cyclePosition, 1);
    expect(st(c).result!.coins, 6);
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
    await ctrl(c).wither(WitherReason.gaveUp);
    expect(st(c).phase, FocusPhase.withered);
    expect(st(c).witherReason, WitherReason.gaveUp);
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
    await ctrl(c).finishStopwatch();
    expect(st(c).phase, FocusPhase.completed);
    expect(st(c).result!.plantedTree, isTrue);
    expect(st(c).cyclePosition, 0);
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

  group('Çıkış kuralı (tanınan süre 10 sn)', () {
    Future<ProviderContainer> focusing() async {
      final c = await make();
      await ctrl(c).start();
      now = now.add(const Duration(minutes: 5));
      return c;
    }

    test('10 sn içinde dönünce kurumaz', () async {
      final c = await focusing();
      expect(await ctrl(c).onAppHidden(), isTrue);
      now = now.add(const Duration(seconds: 10));
      await ctrl(c).onAppResumed();
      expect(st(c).phase, FocusPhase.focusing);
    });

    test('11. saniyede kurur ve nedeni çıkıştır', () async {
      final c = await focusing();
      await ctrl(c).onAppHidden();
      now = now.add(const Duration(seconds: 11));
      await ctrl(c).onAppResumed();
      expect(st(c).phase, FocusPhase.withered);
      expect(st(c).witherReason, WitherReason.leftApp);
    });

    test('ekran kilidi ceza değildir', () async {
      final c = await focusing();
      await ctrl(c).onAppHidden();
      await ctrl(c).onLocked();
      now = now.add(const Duration(minutes: 3));
      await ctrl(c).onAppResumed();
      expect(st(c).phase, FocusPhase.focusing);
    });

    test('kilitliyken süre dolarsa dönünce tamamlanır', () async {
      final c = await focusing();
      await ctrl(c).onAppHidden();
      await ctrl(c).onLocked();
      now = now.add(const Duration(minutes: 30));
      await ctrl(c).onAppResumed();
      expect(st(c).phase, FocusPhase.completed);
    });

    test('kilidi açıp başka uygulamada kalınca süre yeniden başlar', () async {
      final c = await focusing();
      await ctrl(c).onAppHidden();
      await ctrl(c).onLocked();
      now = now.add(const Duration(minutes: 2));
      await ctrl(c).onUnlocked(inForeground: false);
      now = now.add(const Duration(seconds: 30));
      await ctrl(c).onAppResumed();
      expect(st(c).phase, FocusPhase.withered);
    });

    test(
      'bitişten hemen önce çıkılırsa yalnızca bitişe kadarki süre sayılır',
      () async {
        final c = await make();
        await ctrl(c).start();
        now = now.add(const Duration(minutes: 24, seconds: 55));
        await ctrl(c).onAppHidden();
        now = now.add(const Duration(minutes: 1));
        await ctrl(c).onAppResumed();
        expect(st(c).phase, FocusPhase.completed);
      },
    );

    test('arama sırasında çıkış sayılmaz, sayaç durur', () async {
      final c = await focusing();
      await ctrl(c).onCallStarted();
      expect(await ctrl(c).onAppHidden(), isFalse);
      now = now.add(const Duration(minutes: 4));
      await ctrl(c).onCallEnded(inForeground: true);
      await ctrl(c).onAppResumed();
      expect(st(c).phase, FocusPhase.focusing);
      expect(st(c).timer!.remaining(now), const Duration(minutes: 20));
    });

    test('arama bitince uygulama arka plandaysa çıkış başlar', () async {
      final c = await focusing();
      await ctrl(c).onCallStarted();
      now = now.add(const Duration(minutes: 1));
      await ctrl(c).onCallEnded(inForeground: false);
      now = now.add(const Duration(seconds: 20));
      await ctrl(c).onAppResumed();
      expect(st(c).phase, FocusPhase.withered);
    });

    test('tanınan süre 0 ise her çıkış kurutur', () async {
      final c = await make(values: {'graceSeconds': 0});
      await ctrl(c).start();
      await ctrl(c).onAppHidden();
      now = now.add(const Duration(seconds: 1));
      await ctrl(c).onAppResumed();
      expect(st(c).phase, FocusPhase.withered);
    });

    test('uygulama dışarıdayken kapanırsa açılışta kural uygulanır', () async {
      final c1 = await focusing();
      await ctrl(c1).onAppHidden();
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
      expect(st(c2).phase, FocusPhase.withered);
      expect(st(c2).witherReason, WitherReason.leftApp);
    });

    test('molada çıkmak serbesttir', () async {
      final c = await make();
      await ctrl(c).start();
      now = now.add(const Duration(minutes: 25));
      await ctrl(c).tick();
      await ctrl(c).startBreak();
      expect(await ctrl(c).onAppHidden(), isFalse);
    });
  });

  group('Bildirimler', () {
    test(
      'başlayınca bitiş bildirimi planlanır, vazgeçince iptal edilir',
      () async {
        final c = await make();
        await ctrl(c).start();
        expect(notes.focusDoneAt, DateTime(2026, 12, 21, 10, 25));
        await ctrl(c).wither(WitherReason.gaveUp);
        expect(notes.focusDoneAt, isNull);
      },
    );

    test('aramada bitiş bildirimi kayar', () async {
      final c = await make();
      await ctrl(c).start();
      now = now.add(const Duration(minutes: 5));
      await ctrl(c).onCallStarted();
      expect(notes.focusDoneAt, isNull);
      now = now.add(const Duration(minutes: 3));
      await ctrl(c).onCallEnded(inForeground: true);
      expect(notes.focusDoneAt, DateTime(2026, 12, 21, 10, 28));
    });

    test(
      'çıkışta geri dön uyarısı seçilen süreyle gider, kilitte iptal edilir',
      () async {
        final c = await make(values: {'graceSeconds': 30});
        await ctrl(c).start();
        await ctrl(c).onAppHidden();
        expect(notes.calls, contains('leave:30'));
        notes.calls.clear();
        await ctrl(c).onLocked();
        expect(notes.calls, ['cancelLeave']);
      },
    );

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
      await ctrl(c).wither(WitherReason.gaveUp);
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
