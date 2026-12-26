import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:fidan/core/settings/settings.dart';
import 'package:fidan/core/theme/app_theme.dart';
import 'package:fidan/features/farm/farm_board.dart';
import 'package:fidan/features/farm/farm_card.dart';
import 'package:fidan/features/farm/farm_model.dart';
import 'package:fidan/features/farm/farm_samples.dart';
import 'package:fidan/features/farm/share_image.dart';
import 'package:fidan/l10n/generated/app_localizations.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final farm = sampleFarm(FarmSample.middle);
  final bare = farm.copyWith(
    items: [
      for (final i in farm.items)
        if (i.species == null) i,
    ],
  );

  Future<void> show(WidgetTester tester, Widget child) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: child,
        ),
      ),
    );
    await tester.pump();
  }

  Future<Uint8List> pixels(WidgetTester tester, FarmState farm) async {
    final key = GlobalKey();
    await show(
      tester,
      Center(
        child: RepaintBoundary(
          key: key,
          child: SizedBox(width: 350, height: 330, child: FarmCard(farm: farm)),
        ),
      ),
    );
    final box = key.currentContext!.findRenderObject()!;
    final data = await tester.runAsync(() async {
      final image = await (box as RenderRepaintBoundary).toImage();
      return image.toByteData();
    });
    await tester.pumpWidget(const SizedBox());
    return data!.buffer.asUint8List();
  }

  testWidgets('küçük kartta da ağaçlar görünür', (tester) async {
    final a = await pixels(tester, farm);
    final b = await pixels(tester, bare);
    var different = 0;
    for (var i = 0; i < a.length; i += 4) {
      if (a[i] != b[i]) different++;
    }
    expect(different, greaterThan(300));
  });

  testWidgets('Paylaş düğmesi ekrandaki çiftliği verir', (tester) async {
    FarmState? shared;
    await show(
      tester,
      FarmBoard(
        farm: farm,
        change: (c) async => c(farm),
        onShare: (f, origin) async {
          expect(origin.isEmpty, isFalse);
          shared = f;
        },
      ),
    );
    await tester.tap(find.byTooltip('Share'));
    expect(shared, same(farm));
    await tester.pumpWidget(const SizedBox());
  });

  test('paylaşım görseli 1080×1920', () async {
    final ui.Image image = await renderShareImage(
      farm: farm,
      caption: 'Level 6 · This week 7 h 05 min',
      wordmark: 'fidan',
    );
    expect((image.width, image.height), (1080, 1920));
    image.dispose();
  });
}
