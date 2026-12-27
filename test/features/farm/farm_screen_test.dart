import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:fidan/core/rules/farm_rules.dart';
import 'package:fidan/core/rules/game_rules.dart';
import 'package:fidan/core/settings/settings.dart';
import 'package:fidan/core/theme/app_theme.dart';
import 'package:fidan/core/widgets/pills.dart';
import 'package:fidan/data/database/app_database.dart';
import 'package:fidan/features/farm/farm_editing.dart';
import 'package:fidan/features/farm/farm_layout.dart';
import 'package:fidan/features/farm/farm_scene.dart';
import 'package:fidan/features/farm/farm_screen.dart';
import 'package:fidan/features/farm/farm_tool.dart';
import 'package:fidan/features/farm/farm_work.dart';
import 'package:fidan/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  /// Tarlada [wheat] dakika birikmiş gerçek çiftlik.
  Future<void> open(
    WidgetTester tester, {
    required int wheat,
    Size size = const Size(390, 844),
    double notch = 0,
    int seenLevel = 1,
  }) async {
    SharedPreferences.setMockInitialValues({'farmLevelSeen': seenLevel});
    final prefs = await SharedPreferences.getInstance();
    tester.view.physicalSize = size * 3;
    tester.view.padding = FakeViewPadding(top: notch * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.runAsync(
      () => (db.update(db.farmItems)..where((r) => r.id.equals('field_1')))
          .write(FarmItemsCompanion(progressSeconds: Value(wheat * 60))),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const FarmScreen(),
        ),
      ),
    );
    await settle(tester);
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(db.close);
  }

  FarmScene scene(WidgetTester tester) => tester.widget(find.byType(FarmScene));

  Offset screen(WidgetTester tester, Offset world) =>
      MatrixUtils.transformPoint(
        tester
            .widget<InteractiveViewer>(find.byType(InteractiveViewer))
            .transformationController!
            .value,
        world - FarmLayout.world.topLeft,
      );

  Future<(int, FarmItemRow)> saved(WidgetTester tester) async =>
      (await tester.runAsync(() async {
        final p = await db.select(db.userProgress).getSingle();
        final f = await (db.select(
          db.farmItems,
        )..where((r) => r.id.equals('field_1'))).getSingle();
        return (p.coins, f);
      }))!;

  Offset field(WidgetTester tester) =>
      FarmLayout.center(scene(tester).farm.fields.first);

  // Alt sekmeler çıkınca haritaya kalan yer ve çentiğin boyu.
  for (final (name, size, notch) in const [
    ('iPhone SE', Size(375, 587), 20.0),
    ('iPhone 14', Size(390, 761), 47.0),
    ('iPhone 16', Size(393, 769), 59.0),
    ('iPhone 16 Pro Max', Size(440, 873), 62.0),
  ]) {
    testWidgets('$name: açılışta düğmeler tabelaları örtmez', (tester) async {
      await tester.runAsync(
        () => db
            .update(db.userProgress)
            .write(UserProgressCompanion(xp: Value(totalXpForLevel(6)))),
      );
      await open(tester, wheat: 15, size: size, notch: notch, seenLevel: 6);
      final buttons = [
        for (final t in ['Share', 'Shop', 'Arrange'])
          tester.getRect(find.byTooltip(t)),
        tester.getRect(find.byType(FilledButton)),
        tester.getRect(find.byType(CoinPill)),
      ];
      final farm = scene(tester).farm;
      for (final p in FarmParcel.values.where(farm.reaches)) {
        final at = FarmLayout.signs[p]!;
        final board = Rect.fromPoints(
          screen(tester, at + const Offset(-20, -46)),
          screen(tester, at + const Offset(20, -14)),
        );
        for (final b in buttons) {
          expect(b.overlaps(board), isFalse, reason: '$p $board, düğme $b');
        }
      }
      await close(tester);
    });
  }

  testWidgets('dokununca biçilir, tohumla ekilir, ikisi de kaydedilir', (
    tester,
  ) async {
    await open(tester, wheat: 15);
    final harvested = startingCoins + Crop.wheat.produce.coins;

    // Hazır tarla tek dokunuşla biçilir.
    await tester.tapAt(screen(tester, field(tester)));
    await tester.pump(const Duration(milliseconds: 400));
    await settle(tester);
    var (coins, row) = await saved(tester);
    expect(coins, harvested);
    expect(row.crop, isNull);
    expect(find.text('$harvested'), findsOneWidget);

    // Sıra tohumda: tarlaya basıp sürükleyince ekilir, harita kaymaz.
    expect(scene(tester).tool, FarmTool.wheat);
    Matrix4 view() => tester
        .widget<InteractiveViewer>(find.byType(InteractiveViewer))
        .transformationController!
        .value
        .clone();
    final before = view();
    final g = await tester.startGesture(screen(tester, field(tester)));
    await tester.pump();
    await g.moveBy(const Offset(30, 10));
    await g.moveBy(const Offset(-50, 0));
    await g.up();
    await settle(tester);
    expect(view(), before, reason: 'ekerken harita kaymaz');
    (coins, row) = await saved(tester);
    expect((coins, row.crop), (harvested, 'wheat'));
    expect(scene(tester).tool, isNull, reason: 'boş tarla kalmadı');

    // Ekilen tarla değişmez: dokununca tohum değil, kalan süre çıkar.
    await tester.tapAt(screen(tester, field(tester)));
    await tester.pump(const Duration(milliseconds: 400));
    expect(scene(tester).tool, isNull);
    expect(find.text('0 / 15 min'), findsOneWidget);
    await close(tester);
  });

  testWidgets('tohum kutudan tarlaya da sürüklenir', (tester) async {
    await open(tester, wheat: 15);
    await tester.tapAt(screen(tester, field(tester)));
    await tester.pump(const Duration(milliseconds: 400));
    await settle(tester);
    final seed = await tester.startGesture(
      tester.getCenter(find.text('15 min')),
    );
    final target = screen(tester, field(tester));
    await seed.moveTo(target + const Offset(0, 60));
    await seed.moveTo(target);
    await seed.up();
    await settle(tester);
    expect((await saved(tester)).$2.crop, 'wheat');
    await close(tester);
  });

  testWidgets('hepsini topla biçer ve aynı ekini yeniden eker', (tester) async {
    await open(tester, wheat: 15);
    await tester.tap(find.text('Collect all'));
    await settle(tester);
    final (coins, row) = await saved(tester);
    expect(coins, startingCoins + Crop.wheat.produce.coins);
    expect((row.crop, row.progressSeconds), ('wheat', 0));
    expect(find.text('Collect all'), findsNothing);
    await close(tester);
  });

  testWidgets('büyüyen tarla kalan süreyi gösterir', (tester) async {
    await open(tester, wheat: 6);
    await tester.tapAt(screen(tester, field(tester)));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('6 / 15 min'), findsOneWidget);
    expect(
      find.text('Focus for 9 more minutes and it will be ready.'),
      findsOneWidget,
    );
    expect(find.text('Focus for 10 min'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pump();
    expect(find.text('6 / 15 min'), findsNothing);
    await close(tester);
  });

  testWidgets('seviye bir kez kutlanır; dükkândan kümes alınır', (
    tester,
  ) async {
    await tester.runAsync(
      () => db
          .update(db.userProgress)
          .write(
            UserProgressCompanion(
              coins: const Value(40),
              xp: Value(totalXpForLevel(2)),
            ),
          ),
    );
    await open(tester, wheat: 0);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Level 2!'), findsOneWidget);
    expect(find.text('Sunflower'), findsOneWidget);
    expect(find.text('Olive'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt('farmLevelSeen'), 2);

    await tester.tap(find.text('Open the shop'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Level 2!'), findsNothing);
    // Kümes alınabildiği için dükkân onun sekmesinde açılır.
    expect(find.text('Coop'), findsOneWidget);
    // Kümes yokken tavuk alınmaz.
    await tester.tap(find.text('Animals'));
    await tester.pump();
    expect(find.text('Get a coop first'), findsOneWidget);
    await tester.tap(find.text('Buildings'));
    await tester.pump();
    await tester.tap(find.text('Coop'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(scene(tester).draft?.thing, FarmThing.henPen);
    expect((await saved(tester)).$1, 40, reason: 'yeri seçilmeden ödenmez');

    await tester.tap(find.byTooltip('Place'));
    await settle(tester);
    expect((await saved(tester)).$1, 32);
    expect(scene(tester).farm.hens.length, 1);
    expect(scene(tester).editing, isFalse);

    // İkinci tavuk yer istemez, hemen gelir.
    await tester.tap(find.byTooltip('Shop'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Animals'));
    await tester.pump();
    expect(find.text('1 / 3'), findsOneWidget);
    await tester.tap(find.text('Hen'));
    await settle(tester);
    expect((await saved(tester)).$1, 22);
    expect(scene(tester).farm.hens.length, 2);
    await close(tester);
  });
}
