import 'package:drift/native.dart';
import 'package:fidan/core/settings/settings.dart';
import 'package:fidan/data/database/app_database.dart';
import 'package:fidan/features/timer/focus_controller.dart';
import 'package:fidan/features/timer/focus_timer.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late DateTime now;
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
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  setUp(() {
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
}
