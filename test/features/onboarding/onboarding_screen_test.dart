import 'package:drift/native.dart';
import 'package:fidan/core/app.dart';
import 'package:fidan/core/notifications/notifications.dart';
import 'package:fidan/core/settings/settings.dart';
import 'package:fidan/data/database/app_database.dart';
import 'package:flutter/widgets.dart' show PageView, Size, SizedBox, Text;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_notifications.dart';

Future<SharedPreferences> _pumpApp(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final db = AppDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appDatabaseProvider.overrideWithValue(db),
        focusNotificationsProvider.overrideWithValue(FakeNotifications()),
      ],
      child: const FidanApp(),
    ),
  );
  await tester.pump();
  return prefs;
}

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  testWidgets('İlk açılışta tanıtım gelir, son sayfadan Odak açılır', (
    tester,
  ) async {
    final prefs = await _pumpApp(tester);
    expect(find.text('Focus. Grow a farm.'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Start focusing'), findsNothing);

    await tester.tap(find.text('Next'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Give up and your farm stops.'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Focus every day, grow your farm.'), findsOneWidget);

    await tester.tap(find.text('Start your farm'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Start focusing'), findsOneWidget);
    expect(prefs.getBool('onboarding.done'), isTrue);
    await _close(tester);
  });

  testWidgets('Geç tanıtımı kapatır', (tester) async {
    final prefs = await _pumpApp(tester);
    await tester.tap(find.text('Skip'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Start focusing'), findsOneWidget);
    expect(prefs.getBool('onboarding.done'), isTrue);
    await _close(tester);
  });

  testWidgets('büyük yazıda resim küçülür, metin kesilmez', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    // Test yazı tipi gerçeğinden çok geniş; 1,3 burada epey büyük.
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _pumpApp(tester);
    for (var page = 0; page < 3; page++) {
      final view = tester.getRect(find.byType(PageView));
      for (final text in tester.widgetList<Text>(
        find.descendant(of: find.byType(PageView), matching: find.byType(Text)),
      )) {
        final box = tester.getRect(find.byWidget(text));
        expect(box.bottom, lessThanOrEqualTo(view.bottom), reason: text.data);
      }
      if (page == 2) break;
      await tester.tap(find.text('Next'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }
    await _close(tester);
  });
}
