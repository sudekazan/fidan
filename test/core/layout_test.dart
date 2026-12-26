import 'package:drift/native.dart';
import 'package:fidan/core/app.dart';
import 'package:fidan/core/router.dart';
import 'package:fidan/core/settings/settings.dart';
import 'package:fidan/data/database/app_database.dart';
import 'package:fidan/data/repositories/farm_repository.dart';
import 'package:fidan/features/farm/farm_pane.dart';
import 'package:fidan/features/farm/farm_samples.dart';
import 'package:fidan/features/onboarding/onboarding.dart';
import 'package:fidan/features/timer/focus_screen.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Bütün uygulama iPad, yan çevrilmiş telefon ve %200 yazıyla açılır; taşan
/// bir satır testi düşürür.
void main() {
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 15)),
      );
      await tester.pump(const Duration(milliseconds: 120));
    }
  }

  Future<ProviderContainer> open(
    WidgetTester tester,
    Size size, {
    double text = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = text;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    const events = MethodChannel('fidan/device_events');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      events,
      (_) async => null,
    );
    SharedPreferences.setMockInitialValues({
      onboardingDoneKey: true,
      'farmLevelSeen': 10,
      'localeCode': 'tr',
    });
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appDatabaseProvider.overrideWithValue(db),
      ],
    );
    await tester.runAsync(() async {
      await container
          .read(farmRepositoryProvider)
          .change((_) => sampleFarm(FarmSample.middle));
      final p = await db.select(db.userProgress).getSingle();
      await db.update(db.userProgress).replace(p.copyWith(xp: 3000));
    });
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const FidanApp()),
    );
    await settle(tester);
    return container;
  }

  Future<void> close(WidgetTester tester, ProviderContainer container) async {
    final db = container.read(appDatabaseProvider);
    await tester.pumpWidget(const SizedBox());
    container.dispose();
    await tester.pump(const Duration(minutes: 2));
    await tester.runAsync(db.close);
  }

  /// Sekmeleri ve çiftliğin düzenleme ile dükkân ekranlarını gezer.
  Future<void> tour(WidgetTester tester) async {
    await tester.tap(find.text('Çiftlik').last);
    await settle(tester);
    await tester.tap(find.byIcon(Icons.edit_rounded));
    await settle(tester);
    await tester.tap(find.byIcon(Icons.storefront_rounded).last);
    await settle(tester);
    expect(find.text('Hayvanlar'), findsOneWidget);
    // Dükkânın üstündeki boşluğa dokunmak onu kapatır.
    await tester.tapAt(
      tester.getTopRight(find.byType(FidanApp)) + const Offset(-4, 4),
    );
    await settle(tester);
    await tester.tap(find.text('Bitti'));
    await settle(tester);
    for (final tab in ['İstatistik', 'Profil', 'Odak']) {
      await tester.tap(find.text(tab).last);
      await settle(tester);
    }
  }

  testWidgets('telefon: sekmeler altta, çiftlik kendi sekmesinde', (
    tester,
  ) async {
    final c = await open(tester, const Size(390, 844));
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(FarmPane), findsNothing);
    await tour(tester);
    await close(tester, c);
  });

  testWidgets('yatay iPad: çubuk solda, çiftlik zamanlayıcının sağında', (
    tester,
  ) async {
    final c = await open(tester, const Size(1194, 834));
    expect(find.byType(NavigationBar), findsNothing);
    final start = tester.getRect(find.text('Odaklanmaya başla'));
    final farm = tester.getRect(find.byType(FarmPane));
    expect(start.right, lessThan(farm.left));
    expect(farm.right, 1194);
    await tour(tester);
    // Yandaki çiftliğe dokununca sekmesi açılır.
    await tester.tap(find.byType(FarmPane));
    await settle(tester);
    expect(find.byIcon(Icons.edit_rounded), findsOneWidget);
    await close(tester, c);
  });

  testWidgets('dikey iPad: çiftlik zamanlayıcının altında', (tester) async {
    final c = await open(tester, const Size(834, 1194));
    final start = tester.getRect(find.text('Odaklanmaya başla'));
    expect(start.bottom, lessThan(tester.getRect(find.byType(FarmPane)).top));
    await tour(tester);
    await close(tester, c);
  });

  testWidgets('Pro sayfası ve ayarlar iPad ile %200 yazıda ortada, taşmadan', (
    tester,
  ) async {
    for (final (size, text) in const [
      (Size(1194, 834), 1.0),
      (Size(390, 844), 2.0),
    ]) {
      final c = await open(tester, size, text: text);
      final router = GoRouter.of(tester.element(find.byType(FocusScreen)));
      router.go(AppRoutes.pro);
      await settle(tester);
      if (size.width > 1000) {
        final card = tester.getRect(find.byIcon(Icons.psychology_outlined));
        expect(card.left, greaterThan(350));
      }
      router.go('/profile/settings');
      await settle(tester);
      expect(find.text('Ayarlar'), findsWidgets);
      await close(tester, c);
    }
  });

  testWidgets('bölünmüş ekranda iPad telefon düzenine döner', (tester) async {
    final c = await open(tester, const Size(375, 1024));
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(FarmPane), findsNothing);
    await close(tester, c);
  });

  testWidgets('yan çevrilmiş telefon ve %200 yazı taşmaz', (tester) async {
    final side = await open(tester, const Size(844, 390));
    await tour(tester);
    await close(tester, side);
    final big = await open(tester, const Size(390, 844), text: 2);
    await tour(tester);
    await close(tester, big);
  });
}
