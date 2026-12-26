import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:fidan/core/api/remote_config.dart';
import 'package:fidan/core/audio/sounds.dart';
import 'package:fidan/core/blocking/app_blocking.dart';
import 'package:fidan/core/notifications/notifications.dart';
import 'package:fidan/core/settings/settings.dart';
import 'package:fidan/core/theme/app_theme.dart';
import 'package:fidan/data/database/app_database.dart';
import 'package:fidan/features/pro/paywall_screen.dart';
import 'package:fidan/features/pro/pro_controller.dart';
import 'package:fidan/features/profile/profile_screen.dart';
import 'package:fidan/features/profile/settings_screen.dart';
import 'package:fidan/features/timer/focus_timer.dart';
import 'package:fidan/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_notifications.dart';
import '../../helpers/fake_purchases.dart';

void main() {
  final now = DateTime(2026, 12, 17, 15);
  late AppDatabase db;
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    db = AppDatabase(NativeDatabase.memory());
  });

  Widget app(Widget home, {List<Override> overrides = const []}) =>
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(() => now),
          focusNotificationsProvider.overrideWithValue(FakeNotifications()),
          ...overrides,
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: home),
        ),
      );

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(db.close);
  }

  Future<void> seedProgress(WidgetTester tester) => tester.runAsync(() async {
    await db
        .update(db.userProgress)
        .write(
          UserProgressCompanion(
            coins: const Value(42),
            xp: const Value(200), // 3. seviye: 180 + 20
            currentStreak: const Value(4),
            bestStreak: const Value(9),
            lastFocusDate: Value(DateTime(2026, 12, 17)),
            streakFreezes: const Value(1),
          ),
        );
    await db
        .into(db.badges)
        .insert(
          BadgesCompanion.insert(
            id: 'first_tree',
            earnedAt: DateTime(2026, 12, 10),
          ),
        );
  });

  testWidgets('seviye, seri ve rozetler; rozet detayı açılır', (tester) async {
    await seedProgress(tester);
    await tester.pumpWidget(app(const ProfileScreen()));
    await settle(tester);

    expect(find.text('Level 3 · Sprout'), findsOneWidget);
    expect(find.text('160 XP to level 4'), findsOneWidget);
    expect(find.text('4 days'), findsOneWidget);
    expect(find.text('9 days'), findsOneWidget);
    expect(find.text('Freezes 1/2'), findsOneWidget);
    expect(find.text('1/14'), findsOneWidget);

    await tester.tap(find.text('First Sprout'));
    await settle(tester);
    expect(find.text('Complete your first focus session'), findsOneWidget);
    expect(find.text('Earned on December 10, 2026'), findsOneWidget);
    Navigator.of(tester.element(find.text('Complete your first focus session')))
        .pop();
    await settle(tester);

    await tester.ensureVisible(find.text('Orchard'));
    await tester.pump();
    await tester.tap(find.text('Orchard'));
    await settle(tester);
    expect(find.text('Unlock all 8 tree species'), findsOneWidget);
    expect(find.text('Not earned yet'), findsOneWidget);
    await close(tester);
  });

  testWidgets('satın alınamayan Pro ve kapalı koç görünmez', (tester) async {
    await tester.pumpWidget(app(const ProfileScreen()));
    await settle(tester);
    expect(find.text('Try Fidan Pro'), findsNothing);
    expect(find.text('Focus Coach', skipOffstage: false), findsNothing);
    await close(tester);

    db = AppDatabase(NativeDatabase.memory());
    await tester.pumpWidget(
      app(
        const ProfileScreen(),
        overrides: [
          purchaseGatewayProvider.overrideWithValue(FakePurchases()),
          coachAvailableProvider.overrideWithValue(true),
        ],
      ),
    );
    await settle(tester);
    expect(find.text('Try Fidan Pro'), findsOneWidget);
    expect(find.text('Focus Coach', skipOffstage: false), findsOneWidget);
    await close(tester);
  });

  testWidgets('Pro sayfası yalnızca çalışan özellikleri yazar', (tester) async {
    await tester.pumpWidget(
      app(
        const PaywallScreen(),
        overrides: [
          purchaseGatewayProvider.overrideWithValue(FakePurchases()),
          soundLibraryProvider.overrideWith((ref) async => SoundLibrary.empty),
          blockingAvailableProvider.overrideWithValue(false),
        ],
      ),
    );
    await settle(tester);
    expect(find.text('Exclusive trees & 2× coins'), findsOneWidget);
    expect(find.text('Full stats'), findsOneWidget);
    expect(find.text('Focus Coach'), findsNothing);
    expect(find.text('Unlimited app blocking'), findsNothing);
    expect(find.textContaining('sounds'), findsNothing);
    await close(tester);
  });

  testWidgets('günlük hedef ayarlardan değişir', (tester) async {
    await tester.pumpWidget(app(const SettingsScreen()));
    await settle(tester);
    await tester.tap(find.text('Daily goal'));
    await settle(tester);
    // Tekerlekte bir satır aşağısı: 2 h 15 min.
    await tester.drag(find.byType(ListWheelScrollView), const Offset(0, -80));
    await settle(tester);
    await tester.tap(find.byType(FilledButton));
    await settle(tester);
    final p = await tester.runAsync(
      () => db.select(db.userProgress).getSingle(),
    );
    expect(p!.dailyGoalMinutes, greaterThan(120));
    expect(find.text('2 h'), findsNothing);
    await close(tester);
  });

  testWidgets('ayar anahtarı kaydedilir', (tester) async {
    await tester.pumpWidget(app(const SettingsScreen()));
    await settle(tester);
    expect(prefs.getBool('autoBreak'), isNull);
    await tester.tap(find.text('Auto-start breaks'));
    await settle(tester);
    expect(prefs.getBool('autoBreak'), isTrue);

    await tester.scrollUntilVisible(
      find.text('Theme'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Theme'));
    await tester.pump();
    await tester.tap(find.text('Theme'));
    await settle(tester);
    await tester.tap(find.text('Dark'));
    await settle(tester);
    expect(prefs.getInt('themeMode'), ThemeMode.dark.index);
    await close(tester);
  });

  testWidgets('gizlilik ve koşullar sunucudan gelince ayarlarda görünür', (
    tester,
  ) async {
    await tester.pumpWidget(app(const SettingsScreen()));
    await settle(tester);
    expect(find.text('Legal', skipOffstage: false), findsNothing);
    await tester.pumpWidget(const SizedBox());

    await prefs.setString(
      'remoteConfig',
      '{"privacyUrl":"https://ornek.com/p","termsUrl":"https://ornek.com/t"}',
    );
    await tester.pumpWidget(app(const SettingsScreen()));
    await settle(tester);
    await tester.scrollUntilVisible(
      find.text('Terms'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Privacy'), findsOneWidget);
    await close(tester);
  });

  testWidgets('tüm verileri sil: DELETE yazılınca her şey sıfırlanır', (
    tester,
  ) async {
    await seedProgress(tester);
    await tester.pumpWidget(app(const SettingsScreen()));
    await settle(tester);
    await tester.scrollUntilVisible(
      find.text('Delete all data'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Delete all data'));
    await settle(tester);
    await tester.tap(find.text('Delete all data'));
    await settle(tester);

    final confirm = find.widgetWithText(TextButton, 'Delete everything');
    expect(tester.widget<TextButton>(confirm).onPressed, isNull);
    await tester.enterText(find.byType(TextField), 'DELETE');
    await tester.pump();
    expect(tester.widget<TextButton>(confirm).onPressed, isNotNull);
    await tester.tap(confirm);
    await settle(tester);

    final p = await tester.runAsync(
      () => db.select(db.userProgress).getSingle(),
    );
    expect(p!.coins, 5);
    final badges = await tester.runAsync(() => db.select(db.badges).get());
    expect(badges, isEmpty);
    final tags = await tester.runAsync(() => db.select(db.tags).get());
    expect(tags!.map((t) => t.name), ['Study', 'Work', 'Reading']);
    expect(find.text('All data deleted'), findsOneWidget);
    await close(tester);
  });
}
