import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:fidan/core/notifications/notifications.dart';
import 'package:fidan/core/rules/farm_rules.dart';
import 'package:fidan/core/settings/settings.dart';
import 'package:fidan/core/theme/app_theme.dart';
import 'package:fidan/data/database/app_database.dart';
import 'package:fidan/data/repositories/farm_repository.dart';
import 'package:fidan/data/repositories/session_repository.dart';
import 'package:fidan/features/farm/farm_model.dart';
import 'package:fidan/features/farm/farm_scene.dart';
import 'package:fidan/features/farm/farm_work.dart';
import 'package:fidan/features/farm/product_row.dart';
import 'package:fidan/features/timer/focus_controller.dart';
import 'package:fidan/features/timer/focus_screen.dart';
import 'package:fidan/features/timer/focus_timer.dart';
import 'package:fidan/l10n/l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_notifications.dart';

/// Durumu testin verdiği denetleyici.
class _FakeFocus extends FocusController {
  int breakStarts = 0;
  int finishes = 0;

  @override
  FocusState build() => const FocusState();

  @override
  Future<void> restore() async {}

  @override
  Future<void> startBreak() async => breakStarts++;

  @override
  Future<void> finish() async => finishes++;

  void show(FocusState next) => state = next;
}

void main() {
  late AppDatabase db;
  final start = DateTime(2026, 12, 21, 10);
  final session = Session(
    id: 's1',
    startedAt: start,
    mode: SessionMode.pomodoro,
    plannedSeconds: 25 * 60,
    actualSeconds: 25 * 60,
    status: SessionStatus.running,
    speciesId: 'cam',
    coinsEarned: 0,
    cycleIndex: 0,
    blockingUsed: false,
    createdAt: start,
    updatedAt: start,
  );
  final timer = FocusTimer.start(start, planned: const Duration(minutes: 25));
  final result = SessionResult(session: session, plantedTree: true, coins: 6);

  final focusing = FocusState(
    phase: FocusPhase.focusing,
    session: session,
    timer: timer,
  );
  final completed = FocusState(phase: FocusPhase.completed, result: result);
  final withered = FocusState(phase: FocusPhase.withered, result: result);
  final onBreak = FocusState(phase: FocusPhase.onBreak, timer: timer);

  Future<_FakeFocus> open(
    WidgetTester tester, {
    FarmState? farm,
    Map<String, Object> settings = const {},
  }) async {
    SharedPreferences.setMockInitialValues(settings);
    final prefs = await SharedPreferences.getInstance();
    db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final focus = _FakeFocus();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(
            () => start.add(const Duration(minutes: 5)),
          ),
          focusNotificationsProvider.overrideWithValue(FakeNotifications()),
          focusControllerProvider.overrideWith(() => focus),
          if (farm != null)
            farmProvider.overrideWith((ref) => Stream.value(farm)),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const FocusScreen(),
        ),
      ),
    );
    await tester.pump();
    return focus;
  }

  /// Beklenti tutmasa da ekranı kapatır; açık kalan drift akışları testi
  /// bitirmez.
  void screenTest(
    String name,
    Future<void> Function(WidgetTester tester, _FakeFocus focus) body, {
    FarmState? farm,
    Map<String, Object> settings = const {},
  }) => testWidgets(name, (tester) async {
    final focus = await open(tester, farm: farm, settings: settings);
    try {
      await body(tester, focus);
    } finally {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    }
  });

  screenTest('ekranlar arası geçişte eski ekran hata vermez', (
    tester,
    focus,
  ) async {
    final steps = [
      focusing,
      completed,
      onBreak,
      focusing,
      withered,
      const FocusState(),
      focusing,
      completed,
      const FocusState(),
      onBreak,
      const FocusState(),
    ];
    for (final (i, step) in steps.indexed) {
      focus.show(step);
      // Geçişin ortası: eski ve yeni ekran birlikte çizilir.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull, reason: 'adım $i: ${step.phase}');
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.takeException(), isNull, reason: 'adım $i: ${step.phase}');
    }
  });

  screenTest('kaybolan ekranın düğmesi dokunuş almaz', (tester, focus) async {
    focus.show(completed);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final button = find.text('Start 5-min break');
    await tester.ensureVisible(button);
    await tester.pump();
    final at = tester.getCenter(button);
    await tester.tapAt(at);
    expect(focus.breakStarts, 1);

    focus.show(focusing);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(button, findsOneWidget);
    await tester.tapAt(at);
    expect(focus.breakStarts, 1);
    await tester.pump(const Duration(milliseconds: 400));
  });

  screenTest('seans bitince ekran bekler, mola kendiliğinden başlamaz', (
    tester,
    focus,
  ) async {
    focus.show(completed);
    await tester.pump();
    await tester.pump(const Duration(minutes: 1));
    expect(find.textContaining('Break starts in'), findsNothing);
    expect(focus.breakStarts, 0);
  });

  screenTest('mola bitince odak kendiliğinden başlamaz', (tester, focus) async {
    focus.show(
      FocusState(
        phase: FocusPhase.onBreak,
        timer: FocusTimer.start(start, planned: const Duration(minutes: 5)),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 5));
    expect(find.text("Break's over"), findsOneWidget);
    expect(find.text('Start next focus').hitTestable(), findsOneWidget);
    expect(find.text('Not now').hitTestable(), findsOneWidget);
  });

  /// Buğdayı yeni ekilmiş, ineği 10 dakikada olan çiftlik.
  const growing = FarmState(
    items: [
      FarmItem(
        id: 'field_1',
        thing: FarmThing.field,
        cell: (-8, -2),
        crop: Crop.wheat,
      ),
    ],
    cows: [FarmAnimal('cow_1', 10 * 60)],
  );

  screenTest('seanstan önce nelerin hazır olacağı yazar', (tester, _) async {
    await tester.pump();
    expect(find.text('On your farm in 25 min'), findsOneWidget);
    expect(find.text('Will be ready'), findsNWidgets(2));

    // Süre değişince liste de değişir.
    await tester.tap(find.text('15'));
    await tester.pump();
    expect(find.text('On your farm in 15 min'), findsOneWidget);
    expect(find.text('Will be ready'), findsOneWidget);
    expect(find.text('5 min to go'), findsOneWidget);
    expect(find.text('Start focusing'), findsOneWidget);
  }, farm: growing);

  screenTest('toplanmamış ürün ve boş tarla seanstan önce hatırlatılır', (
    tester,
    _,
  ) async {
    await tester.pump();
    expect(find.byType(FarmNudge), findsOneWidget);
    expect(find.text('You have produce to collect'), findsOneWidget);
  }, farm: const FarmState(hens: [FarmAnimal('hen_1', 15 * 60)]));

  screenTest('odakta çiftlik görünür, dokunulmaz ve büyür', (
    tester,
    focus,
  ) async {
    focus.show(focusing);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final scene = tester.widget<FarmScene>(find.byType(FarmScene));
    expect(scene.calm, isTrue);
    // 5 dakika geçti.
    expect(scene.farm.fields.single.seconds, 5 * 60);
    expect(find.byType(FarmScene).hitTestable(), findsNothing);
    expect(find.text('20:00'), findsOneWidget);
    // Buğdaya 10, süte 15 dakika var.
    expect(find.text('10 min'), findsOneWidget);
    expect(find.text('15 min'), findsOneWidget);
  }, farm: growing);

  screenTest('erken bitirirken ne olacağı yazar', (tester, focus) async {
    focus.show(focusing);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.ensureVisible(find.text('End early'));
    await tester.tap(find.text('End early'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    // 5 dakika geçti: çiftlik büyümez.
    expect(find.textContaining("hasn't been 10 minutes"), findsOneWidget);
    expect(find.text('Give up without saving'), findsOneWidget);
    await tester.tap(find.text('End early').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(focus.finishes, 1);
  }, farm: growing);

  screenTest('sonuç ekranında hepsi toplanır, yoldakiler görünür', (
    tester,
    focus,
  ) async {
    await tester.runAsync(
      () => (db.update(db.farmItems)..where((r) => r.id.equals('field_1')))
          .write(const FarmItemsCompanion(progressSeconds: Value(15 * 60))),
    );
    focus.show(
      FocusState(
        phase: FocusPhase.completed,
        result: SessionResult(
          session: session,
          plantedTree: true,
          farm: growing.grow(const Duration(minutes: 15)),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Harvest time!'), findsOneWidget);
    expect(find.text('+3 coins'), findsOneWidget);
    expect(find.text('5 min to go'), findsOneWidget);

    // Tek ana düğme: önce toplar, sonra molayı başlatır.
    expect(find.text('Start 5-min break'), findsNothing);
    expect(find.text('Skip break'), findsOneWidget);
    await tester.tap(find.text('Collect all'));
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Collected: +3 coins'), findsOneWidget);
    expect(find.text('Collect all'), findsNothing);
    // Çift dokunuşun ikincisi molayı başlatmaz.
    await tester.tap(find.text('Start 5-min break'));
    expect(focus.breakStarts, 0);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.text('Start 5-min break'));
    expect(focus.breakStarts, 1);
    final coins = await tester.runAsync(
      () => db.select(db.userProgress).getSingle(),
    );
    expect(coins!.coins, startingCoins + 3);
  });

  screenTest(
    'mola kendiliğinden başlarken ürünler toplanır',
    (tester, focus) async {
      await tester.runAsync(
        () => (db.update(db.farmItems)..where((r) => r.id.equals('field_1')))
            .write(const FarmItemsCompanion(progressSeconds: Value(20 * 60))),
      );
      focus.show(
        FocusState(
          phase: FocusPhase.completed,
          result: SessionResult(
            session: session,
            plantedTree: true,
            farm: growing.grow(const Duration(minutes: 20)),
          ),
        ),
      );
      await tester.pump();
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      for (var i = 0; i < 4; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(focus.breakStarts, 1);
      final (coins, field) = (await tester.runAsync(
        () async => (
          (await db.select(db.userProgress).getSingle()).coins,
          await (db.select(
            db.farmItems,
          )..where((r) => r.id.equals('field_1'))).getSingle(),
        ),
      ))!;
      expect(coins, startingCoins + 3);
      expect(field.progressSeconds, 5 * 60);
    },
    farm: growing,
    settings: {'autoBreak': true},
  );
}
