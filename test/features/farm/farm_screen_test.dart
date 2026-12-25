import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:fidan/core/rules/farm_rules.dart';
import 'package:fidan/core/settings/settings.dart';
import 'package:fidan/core/theme/app_theme.dart';
import 'package:fidan/data/database/app_database.dart';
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
  Future<void> open(WidgetTester tester, {required int wheat}) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    tester.view.physicalSize = const Size(1170, 2532);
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

  testWidgets('orakla biçilir, tohumla ekilir, ikisi de kaydedilir', (
    tester,
  ) async {
    await open(tester, wheat: 15);
    final harvested = startingCoins + Crop.wheat.produce.coins;

    // Tarlaya dokununca orak gelir.
    await tester.tapAt(screen(tester, field(tester)));
    await tester.pump(const Duration(milliseconds: 400));
    expect(scene(tester).tool, FarmTool.sickle);

    final view = tester
        .widget<InteractiveViewer>(find.byType(InteractiveViewer))
        .transformationController!
        .value
        .clone();
    final g = await tester.startGesture(screen(tester, field(tester)));
    await tester.pump();
    await g.moveBy(const Offset(30, 10));
    await g.moveBy(const Offset(-50, 0));
    await g.up();
    await settle(tester);
    expect(
      tester
          .widget<InteractiveViewer>(find.byType(InteractiveViewer))
          .transformationController!
          .value,
      view,
      reason: 'biçerken harita kaymaz',
    );
    var (coins, row) = await saved(tester);
    expect(coins, harvested);
    expect(row.crop, isNull);
    expect(find.text('$harvested'), findsOneWidget);

    // Sıra tohumda: kutudan tarlaya sürüklenir.
    expect(scene(tester).tool, FarmTool.wheat);
    final seed = await tester.startGesture(
      tester.getCenter(find.text('15 min')),
    );
    final target = screen(tester, field(tester));
    await seed.moveTo(target + const Offset(0, 60));
    await seed.moveTo(target);
    await seed.up();
    await settle(tester);
    (coins, row) = await saved(tester);
    expect((coins, row.crop), (harvested, 'wheat'));
    expect(scene(tester).tool, isNull, reason: 'boş tarla kalmadı');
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
}
