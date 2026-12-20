import 'package:drift/native.dart';
import 'package:fidan/core/app.dart';
import 'package:fidan/core/notifications/notifications.dart';
import 'package:fidan/core/settings/settings.dart';
import 'package:fidan/data/database/app_database.dart';
import 'package:flutter/widgets.dart' show SizedBox;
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
    expect(find.text('Focus. Grow a forest.'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Start focusing'), findsNothing);

    await tester.tap(find.text('Next'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Leave the app and your tree withers.'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Focus every day, grow your forest.'), findsOneWidget);

    await tester.tap(find.text('Plant your first tree'));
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
}
