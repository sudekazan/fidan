import 'package:drift/native.dart';
import 'package:fidan/core/blocking/app_blocking.dart';
import 'package:fidan/core/settings/settings.dart';
import 'package:fidan/core/theme/app_theme.dart';
import 'package:fidan/data/database/app_database.dart';
import 'package:fidan/features/pro/pro_controller.dart';
import 'package:fidan/features/profile/blocking_screen.dart';
import 'package:fidan/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_blocking.dart';
import '../../helpers/fake_purchases.dart';

void main() {
  late FakeBlocking blocking;

  Future<Widget> app({bool proVisible = true}) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    return ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appDatabaseProvider.overrideWithValue(db),
        appBlockingProvider.overrideWithValue(blocking),
        purchaseGatewayProvider.overrideWithValue(FakePurchases()),
        proVisibleProvider.overrideWithValue(proVisible),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const BlockingScreen(),
      ),
    );
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  setUp(() => blocking = FakeBlocking());

  testWidgets('izin yoksa önce açıklama ve izin düğmesi', (tester) async {
    blocking.authorized = false;
    await tester.pumpWidget(await app());
    await settle(tester);
    expect(find.text('Allow Screen Time'), findsOneWidget);
    await tester.tap(find.text('Allow Screen Time'));
    await settle(tester);
    expect(find.text('During focus only'), findsOneWidget);
  });

  testWidgets('ücretsiz sınırı aşan seçim Pro alınmazsa saklanmaz', (
    tester,
  ) async {
    blocking.nextPick = const BlockingSelection(apps: 2, categories: 1);
    await tester.pumpWidget(await app());
    await settle(tester);
    expect(find.text('2 apps · 0 categories'), findsOneWidget);
    await tester.tap(find.text('Apps to block'));
    await settle(tester);
    expect(find.text('Up to 3 apps on the free plan'), findsOneWidget);
    await tester.tap(find.text('Not now'));
    await settle(tester);
    expect(blocking.selection, const BlockingSelection(apps: 2));
  });

  testWidgets('sınır içindeki seçim saklanır', (tester) async {
    blocking.nextPick = const BlockingSelection(apps: 3);
    await tester.pumpWidget(await app());
    await settle(tester);
    await tester.tap(find.text('Apps to block'));
    await settle(tester);
    expect(find.text('3 apps · 0 categories'), findsOneWidget);
  });

  testWidgets("Pro satılmıyorken Pro'dan söz edilmez, sınır yine uygulanır", (
    tester,
  ) async {
    blocking.nextPick = const BlockingSelection(apps: 4);
    await tester.pumpWidget(await app(proVisible: false));
    await settle(tester);
    expect(find.textContaining('Pro'), findsNothing);
    await tester.tap(find.text('Apps to block'));
    await settle(tester);
    expect(find.text('Choose up to 3 apps'), findsOneWidget);
    expect(find.textContaining('Pro'), findsNothing);
    await tester.tap(find.text('Close'));
    await settle(tester);
    expect(blocking.selection, const BlockingSelection(apps: 2));
  });
}
