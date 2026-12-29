// README'deki ekran görüntülerini üretir: gerçek ekranlar, örnek çiftlik.
// Çalıştırma (proje kökünden):
//   flutter test tool/render_readme_screens.dart
// Çıktı: docs/gorseller/*.png
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:fidan/core/rules/game_rules.dart';
import 'package:fidan/core/app.dart';
import 'package:fidan/core/notifications/notifications.dart';
import 'package:fidan/core/settings/settings.dart';
import 'package:fidan/data/database/app_database.dart';
import 'package:fidan/data/repositories/farm_repository.dart';
import 'package:fidan/features/farm/farm_samples.dart';
import 'package:fidan/features/timer/focus_timer.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../test/helpers/fake_notifications.dart';

const _dir = 'docs/gorseller';
const _size = Size(390, 844);

/// Test ortamı yazıları kutu olarak çizer; gerçek yazı tipleri yüklenir.
Future<void> _loadFonts() async {
  final flutter = Platform.environment['FLUTTER_ROOT']!;
  ByteData read(String path) =>
      ByteData.sublistView(File(path).readAsBytesSync());
  await (FontLoader('Nunito')..addFont(
        Future.value(read('assets/fonts/Nunito-VariableFont_wght.ttf')),
      ))
      .load();
  await (FontLoader('MaterialIcons')..addFont(
        Future.value(
          read(
            '$flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
          ),
        ),
      ))
      .load();
}

void main() {
  testWidgets('README görselleri', (tester) async {
    await tester.runAsync(_loadFonts);
    debugDisableShadows = false;
    tester.view.physicalSize = _size * 2;
    tester.view.devicePixelRatio = 2;
    tester.view.padding = const FakeViewPadding(top: 47 * 2, bottom: 34 * 2);
    tester.platformDispatcher.localesTestValue = const [Locale('tr')];
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    // Test yardımcısı; bu dosya da yalnızca `flutter test` ile çalışır.
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({
      'onboarding.done': true,
      'farmLevelSeen': 99,
    });
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    final farm = sampleFarm(FarmSample.full);
    // Seviye ve coin her ekranda örnek çiftlikle aynı görünsün.
    await tester.runAsync(
      () => db
          .update(db.userProgress)
          .write(
            UserProgressCompanion(
              xp: Value(totalXpForLevel(farm.level)),
              coins: Value(farm.coins),
            ),
          ),
    );
    var now = DateTime(2026, 12, 29, 10);
    final key = GlobalKey();

    Future<void> settle() async {
      for (var i = 0; i < 12; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> shoot(String name) async {
      await settle();
      final box = key.currentContext!.findRenderObject()!;
      await tester.runAsync(() async {
        final image = await (box as RenderRepaintBoundary).toImage(
          pixelRatio: 2,
        );
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$_dir/$name.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(png!.buffer.asUint8List());
      });
    }

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(() => now),
          focusNotificationsProvider.overrideWithValue(FakeNotifications()),
          farmProvider.overrideWith((ref) => Stream.value(farm)),
        ],
        child: RepaintBoundary(key: key, child: const FidanApp()),
      ),
    );
    await shoot('odak');

    await tester.tap(find.text('Çiftlik'));
    await shoot('ciftlik');

    await tester.tap(find.text('Odak').last);
    await settle();
    await tester.tap(find.text('Odaklanmaya başla'));
    await settle();
    // Bildirim sorusu ilk seansta çıkar.
    await tester.tap(find.text('Şimdi değil'));
    await settle();
    now = now.add(const Duration(minutes: 16));
    await tester.pump(const Duration(seconds: 1));
    await shoot('seans');

    debugDisableShadows = true;
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(db.close);
  });
}
