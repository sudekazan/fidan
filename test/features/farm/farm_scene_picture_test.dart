import 'package:fidan/core/rules/farm_rules.dart';
import 'package:fidan/core/settings/settings.dart';
import 'package:fidan/features/farm/farm_editing.dart';
import 'package:fidan/features/farm/farm_layout.dart';
import 'package:fidan/features/farm/farm_model.dart';
import 'package:fidan/features/farm/farm_painter.dart';
import 'package:fidan/features/farm/farm_samples.dart';
import 'package:fidan/features/farm/farm_scene.dart';
import 'package:fidan/features/farm/farm_tool.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/picture_match.dart';

/// Haritanın görünümü kayıtlı görüntülerle aynı kalmalı.
void main() {
  const pictures = 'test/features/farm/goruntuler';
  final key = GlobalKey();
  final scene = GlobalKey<FarmSceneState>();

  /// Bütün hayvan, ağaç ve hareketli süslerin olduğu çiftlik.
  final full =
      [
        (FarmThing.windmill, const Offset(300, 440)),
        (FarmThing.fountain, const Offset(230, 440)),
        (FarmThing.scarecrow, const Offset(130, 440)),
        (FarmThing.fence, const Offset(60, 450)),
      ].fold(sampleFarm(FarmSample.full), (farm, e) {
        final item = farm.placeNear(farm.newItem(e.$1), e.$2);
        return farm.put(item!);
      });

  Future<void> show(
    WidgetTester tester,
    FarmScene child, {
    double seconds = 3.1,
  }) async {
    SharedPreferences.setMockInitialValues({'haptics': false});
    final prefs = await SharedPreferences.getInstance();
    tester.view.physicalSize = const Size(390, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          home: RepaintBoundary(key: key, child: child),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(Duration(milliseconds: (seconds * 1000).round()));
  }

  Future<void> matches(WidgetTester tester, String name) async {
    await expectPicture(
      tester,
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary,
      '$pictures/$name.png',
    );
    await tester.pumpWidget(const SizedBox());
  }

  testWidgets('gündüz: balonlar, tabelalar ve hareket', (tester) async {
    await show(tester, FarmScene(farm: full, levelText: (l) => 'Sv $l'));
    await matches(tester, 'gunduz');
  });

  testWidgets('gece: fenerler ve ateş böcekleri', (tester) async {
    await show(tester, FarmScene(farm: full, night: true), seconds: 5.7);
    await matches(tester, 'gece');
  });

  testWidgets('odak: sakin sahne', (tester) async {
    await show(tester, FarmScene(farm: full, calm: true), seconds: 1.4);
    await matches(tester, 'odak');
  });

  testWidgets('düzenleme: ağıl havada, kareler görünür', (tester) async {
    final farm = sampleFarm(FarmSample.middle);
    final pen = farm.first(FarmThing.cowPen)!;
    await show(
      tester,
      FarmScene(
        farm: farm,
        editing: true,
        draft: pen.at((pen.cell!.$1 - 1, pen.cell!.$2 + 1)),
        controls: const SizedBox(
          width: 90,
          height: 30,
          child: ColoredBox(color: Colors.black),
        ),
      ),
    );
    await matches(tester, 'duzenleme');
  });

  testWidgets('iş: elde orak, yükselen coin', (tester) async {
    final farm = sampleFarm(FarmSample.middle);
    await show(
      tester,
      FarmScene(key: scene, farm: farm, tool: FarmTool.sickle),
    );
    scene.currentState!
      ..pop(farm.first(FarmThing.henPen)!, 3)
      ..sweepTo(const Offset(150, 260));
    await tester.pump(const Duration(milliseconds: 400));
    await matches(tester, 'is');
  });

  testWidgets('dokunulan inek zıplar', (tester) async {
    final farm = sampleFarm(FarmSample.middle);
    await show(tester, FarmScene(key: scene, farm: farm));
    final pen = FarmLayout.center(farm.first(FarmThing.cowPen)!);
    // Hayvanlar gezdiği için ağılın içinde birkaç noktaya basılır.
    final box = scene.currentContext!.findRenderObject()! as RenderBox;
    final view = tester
        .widget<InteractiveViewer>(find.byType(InteractiveViewer))
        .transformationController!
        .value;
    for (var dx = -30.0; dx <= 30; dx += 15) {
      await tester.tapAt(
        box.localToGlobal(
          MatrixUtils.transformPoint(
            view,
            pen + Offset(dx, -10) - FarmLayout.world.topLeft,
          ),
        ),
      );
    }
    await tester.pump(const Duration(milliseconds: 180));
    await matches(tester, 'ziplama');
  });

  testWidgets('hareketi azalt açıkken sahne durur', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await show(tester, FarmScene(farm: full));
    await matches(tester, 'duran');
  });

  testWidgets('paylaşım görselindeki çiftlik', (tester) async {
    await tester.pumpWidget(
      Center(
        child: RepaintBoundary(
          key: key,
          child: CustomPaint(size: const Size(320, 387), painter: _Still(full)),
        ),
      ),
    );
    await matches(tester, 'paylasim');
  });
}

class _Still extends CustomPainter {
  const _Still(this.farm);
  final FarmState farm;

  @override
  void paint(Canvas canvas, Size size) => paintFarmStill(canvas, size, farm);

  @override
  bool shouldRepaint(_Still old) => false;
}
