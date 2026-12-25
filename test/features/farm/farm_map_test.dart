import 'package:fidan/core/settings/settings.dart';
import 'package:fidan/core/theme/app_theme.dart';
import 'package:fidan/features/farm/farm_animals.dart';
import 'package:fidan/features/farm/farm_layout.dart';
import 'package:fidan/features/farm/farm_model.dart';
import 'package:fidan/features/farm/farm_preview_screen.dart';
import 'package:fidan/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('örnek çiftlikler sınırları aşmaz', () {
    for (final s in FarmSample.values) {
      final f = sampleFarm(s);
      expect(f.fields.length, inInclusiveRange(1, FarmState.maxFields));
      expect(f.cows, lessThanOrEqualTo(FarmState.maxCows));
      expect(f.hens, lessThanOrEqualTo(FarmState.maxHens));
      expect(f.trees.length, lessThanOrEqualTo(FarmState.maxTrees));
    }
  });

  test('hayvanlar çitten çıkmaz ve sıçramadan ilerler', () {
    const pen = FarmLayout.cowPen;
    const half = FarmLayout.cowPenHalf;
    for (var k = 0; k < 6; k++) {
      final cow = Wanderer(
        index: k,
        count: 6,
        pen: pen,
        half: half,
        period: 13,
        speed: 9,
        strideLength: 13,
        pecks: false,
      );
      var last = cow.at(0).position;
      for (var t = 0.0; t < 120; t += 0.1) {
        final p = cow.at(t).position;
        final d =
            (p.dx - pen.dx).abs() / half.width +
            (p.dy - pen.dy).abs() / half.height;
        expect(d, lessThan(1), reason: 'inek $k, t=$t');
        expect((p - last).distance, lessThan(4), reason: 'inek $k, t=$t');
        last = p;
      }
    }
  });

  group('deneme ekranı', () {
    Future<void> open(
      WidgetTester tester, {
      bool reduce = false,
      Size size = const Size(1170, 2532),
    }) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            theme: AppTheme.light,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: reduce),
              child: child!,
            ),
            home: const FarmPreviewScreen(),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }

    TransformationController view(WidgetTester tester) => tester
        .widget<InteractiveViewer>(find.byType(InteractiveViewer))
        .transformationController!;

    testWidgets('kaydırınca harita kenardan taşmaz', (tester) async {
      await open(tester);
      final before = view(tester).value.getTranslation().x;
      await tester.drag(find.byType(InteractiveViewer), const Offset(-80, 0));
      await tester.pump();
      expect(view(tester).value.getTranslation().x, lessThan(before));
      await tester.drag(find.byType(InteractiveViewer), const Offset(3000, 0));
      await tester.pump(const Duration(seconds: 2));
      expect(view(tester).value.getTranslation().x, lessThanOrEqualTo(0.01));
      await tester.pumpWidget(const SizedBox());
    });

    for (final (name, size) in const [
      ('iPhone', Size(1170, 2532)),
      ('iPad dikey', Size(2460, 3540)),
      ('iPad yatay', Size(3540, 2460)),
    ]) {
      testWidgets('$name: harita her yöne ve çapraz kayar', (tester) async {
        await open(tester, size: size);
        final viewer = find.byType(InteractiveViewer);
        Offset at() {
          final v = view(tester).value.getTranslation();
          return Offset(v.x, v.y);
        }

        Future<Offset> dragged(Offset by) async {
          final from = at();
          final g = await tester.startGesture(tester.getCenter(viewer));
          // İlk hareket yalnızca sürüklemeyi başlatır.
          await g.moveBy(by / 2);
          await g.moveBy(by / 2);
          await tester.pump(const Duration(milliseconds: 200));
          await g.up();
          await tester.pump();
          return at() - from;
        }

        final home = view(tester).value.clone();
        final far = FarmLayout.minScale(size / 3);
        // Açılıştaki yakınlıkta ve en uzak bakışta, haritanın ortasında.
        final farthest = Matrix4.identity()
          ..translateByDouble(
            (size.width / 3 - FarmLayout.world.width * far) / 2,
            (size.height / 3 - FarmLayout.world.height * far) / 2,
            0,
            1,
          )
          ..scaleByDouble(far, far, 1, 1);
        for (final start in [home, farthest]) {
          for (final dx in [-1.0, 0.0, 1.0]) {
            for (final dy in [-1.0, 0.0, 1.0]) {
              if (dx == 0 && dy == 0) continue;
              view(tester).value = start.clone();
              await tester.pump();
              final moved = await dragged(Offset(dx, dy) * 50);
              expect(moved.dx.sign, dx, reason: '$dx,$dy → $moved');
              expect(moved.dy.sign, dy, reason: '$dx,$dy → $moved');
            }
          }
        }
        await tester.pumpWidget(const SizedBox());
      });
    }

    testWidgets('örnek değişince ve hayvana dokununca hata olmaz', (
      tester,
    ) async {
      await open(tester);
      for (final label in ['Start', 'Full']) {
        await tester.tap(find.text(label));
        await tester.pump(const Duration(milliseconds: 500));
      }
      final m = view(tester).value;
      final cow = FarmLayout.cowPen - FarmLayout.world.topLeft;
      await tester.tapAt(MatrixUtils.transformPoint(m, cow));
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('hareketi azalt açıkken sahne durur', (tester) async {
      await open(tester, reduce: true);
      await tester.pump(const Duration(seconds: 1));
      expect(tester.binding.hasScheduledFrame, isFalse);
      await tester.pumpWidget(const SizedBox());
    });
  });
}
