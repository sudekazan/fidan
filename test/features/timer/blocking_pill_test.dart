import 'package:drift/native.dart';
import 'package:fidan/core/app.dart';
import 'package:fidan/core/blocking/app_blocking.dart';
import 'package:fidan/core/notifications/notifications.dart';
import 'package:fidan/core/settings/settings.dart';
import 'package:fidan/data/database/app_database.dart';
import 'package:fidan/features/profile/blocking_screen.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show BackButton;
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_blocking.dart';
import '../../helpers/fake_notifications.dart';

/// Odak ekranında, etiketin yanındaki engelleme düğmesi.
void main() {
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  void pillTest(
    String name,
    Future<void> Function(WidgetTester tester, FakeBlocking blocking) body, {
    bool authorized = true,
    bool available = true,
    BlockingSelection selection = const BlockingSelection(apps: 2),
    Map<String, Object> settings = const {},
  }) => testWidgets(name, (tester) async {
    SharedPreferences.setMockInitialValues({
      'onboarding.done': true,
      ...settings,
    });
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final blocking = FakeBlocking()
      ..authorized = authorized
      ..selection = selection;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          focusNotificationsProvider.overrideWithValue(FakeNotifications()),
          appBlockingProvider.overrideWithValue(blocking),
          if (!available) blockingAvailableProvider.overrideWithValue(false),
        ],
        child: const FidanApp(),
      ),
    );
    await settle(tester);
    try {
      await body(tester, blocking);
    } finally {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    }
  });

  pillTest('izin yokken kurmaya çağırır', (tester, _) async {
    expect(find.text('Block apps'), findsOneWidget);
  }, authorized: false);

  pillTest('seçim yokken kurmaya çağırır', (tester, _) async {
    expect(find.text('Block apps'), findsOneWidget);
  }, selection: const BlockingSelection());

  pillTest('seçilen uygulama sayısı yazar', (tester, _) async {
    expect(find.text('2 apps blocked'), findsOneWidget);
  });

  pillTest('yalnızca kategori seçiliyse kategori sayısı yazar', (
    tester,
    _,
  ) async {
    expect(find.text('1 category blocked'), findsOneWidget);
  }, selection: const BlockingSelection(categories: 1));

  pillTest('karışık seçimde yalnızca açık olduğu yazar', (tester, _) async {
    expect(find.text('Blocking on'), findsOneWidget);
  }, selection: const BlockingSelection(apps: 1, domains: 2));

  pillTest('engelleme kapatılmışsa kapalı yazar', (tester, _) async {
    expect(find.text('Blocking off'), findsOneWidget);
  }, settings: {'blockDuringFocus': false});

  pillTest('özellik kapalıysa düğme görünmez', (tester, _) async {
    expect(find.text('Start focusing'), findsOneWidget);
    expect(find.text('2 apps blocked'), findsNothing);
  }, available: false);

  pillTest(
    'engelleme ekranını açar, geri dönünce odak ekranı günceldir',
    (tester, blocking) async {
      await tester.tap(find.text('Block apps'));
      await settle(tester);
      expect(find.byType(BlockingScreen).hitTestable(), findsOneWidget);

      await tester.tap(find.text('Allow Screen Time'));
      await settle(tester);
      blocking.nextPick = const BlockingSelection(apps: 3);
      await tester.tap(find.text('Apps to block'));
      await settle(tester);
      await tester.tap(find.byType(BackButton));
      await settle(tester);
      expect(find.byType(BlockingScreen), findsNothing);
      expect(find.text('Start focusing').hitTestable(), findsOneWidget);
      expect(find.text('3 apps blocked'), findsOneWidget);
    },
    authorized: false,
    selection: const BlockingSelection(),
  );

  pillTest('uygulamaya dönünce izin yeniden okunur', (tester, blocking) async {
    expect(find.text('2 apps blocked'), findsOneWidget);
    blocking.authorized = false;
    for (final s in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await settle(tester);
    expect(find.text('Block apps'), findsOneWidget);
  });
}
