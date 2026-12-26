import 'package:fidan/core/widgets/sheet.dart';
import 'package:fidan/core/rules/farm_rules.dart';
import 'package:fidan/core/settings/settings.dart';
import 'package:fidan/core/theme/app_theme.dart';
import 'package:fidan/features/farm/farm_board.dart';
import 'package:fidan/features/farm/farm_layout.dart';
import 'package:fidan/features/farm/farm_model.dart';
import 'package:fidan/features/farm/farm_samples.dart';
import 'package:fidan/features/farm/farm_scene.dart';
import 'package:fidan/features/farm/farm_work.dart';
import 'package:fidan/l10n/generated/app_localizations.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Ekran okuyucu açıkken harita yerine kullanılan liste.
void main() {
  // Düğmede de aynı ad yazar; açık olan sayfanın başlığı.
  final listTitle = find.widgetWithText(SheetBody, 'Çiftlik listesi');

  late FarmState farm;

  Future<void> open(
    WidgetTester tester, {
    bool reader = true,
    ThemeData? theme,
  }) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          theme: theme ?? AppTheme.light,
          locale: const Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(accessibleNavigation: reader, disableAnimations: true),
            child: child!,
          ),
          home: StatefulBuilder(
            builder: (context, setState) => FarmBoard(
              farm: farm,
              change: (change) async {
                setState(() => farm = change(farm));
                return farm;
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> press(WidgetTester tester, String label) async {
    await tester.ensureVisible(find.text(label).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(label).first);
    await tester.pumpAndSettle();
  }

  setUp(() => farm = sampleFarm(FarmSample.middle));

  testWidgets('liste düğmesi yalnızca ekran okuyucu açıkken görünür', (
    tester,
  ) async {
    await open(tester, reader: false);
    expect(find.byTooltip('Çiftlik listesi'), findsNothing);
    await open(tester);
    expect(find.byTooltip('Çiftlik listesi'), findsOneWidget);
  });

  testWidgets('listeden toplanır, ekilir ve arazi alınır', (tester) async {
    farm = farm.copyWith(coins: 5000);
    await open(tester);
    final n = farm.readyIds.length;
    expect(
      find.bySemanticsLabel('Çiftlik haritası. $n ürün toplanmaya hazır.'),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Çiftlik listesi'));
    await tester.pumpAndSettle();

    final ripe = farm.fields.firstWhere((f) => f.ready);
    final before = farm.coins;
    expect(ripe.crop, Crop.wheat);
    await press(tester, 'Buğday topla');
    expect(farm.coins, before + Crop.wheat.produce.coins);
    expect(farm.fields.firstWhere((f) => f.id == ripe.id).crop, isNull);

    await press(tester, 'Ayçiçeği ek');
    expect(farm.fields.firstWhere((f) => f.id == ripe.id).crop, Crop.sunflower);

    final owned = farm.parcels.length;
    final first = FarmParcel.values.firstWhere(
      (p) => p != FarmParcel.home && !farm.parcels.contains(p),
    );
    expect(FarmLayout.sizes[first], greaterThan(0));
    await press(tester, '${first.price} coin ile satın al');
    // Liste kapanır, arazinin kendi sayfası açılır.
    expect(listTitle, findsNothing);
    await tester.tap(find.text('${first.price} coin ile satın al'));
    await tester.pumpAndSettle();
    expect(farm.parcels.length, owned + 1);
  });

  testWidgets('koyu temada gece olur; hareket kapalıyken sahne durur', (
    tester,
  ) async {
    // Bir şey hâlâ oynuyor olsaydı pumpAndSettle bitmezdi.
    await open(tester, theme: AppTheme.dark);
    expect(tester.widget<FarmScene>(find.byType(FarmScene)).night, isTrue);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('çiftlikte ve listede her düğmenin adı var', (tester) async {
    final handle = tester.ensureSemantics();
    await open(tester);
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await tester.tap(find.byTooltip('Çiftlik listesi'));
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    Navigator.pop(tester.element(listTitle));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Dükkân'));
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    // Dükkân kartı tek parça okunur: ad, bilgi ve fiyat.
    final cow = tester.getSemantics(find.text('İnek'));
    expect(cow.label, allOf(contains('İnek'), contains('coin')));
    expect(cow.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    handle.dispose();
  });

  test('yatay ekranda evin ve ahırın tepesi görünür', () {
    for (final view in const [
      Size(1098, 834), // 11 inç iPad, çubuk çıkınca
      Size(1280, 1024), // 13 inç iPad
    ]) {
      final corner = FarmLayout.homeCorner(view);
      final shown = corner & view / FarmLayout.homeScale(view);
      expect(shown.top, lessThanOrEqualTo(FarmLayout.frame.top + 60));
      expect(shown.bottom, greaterThan(744), reason: 'iskele de görünür');
    }
  });
}
