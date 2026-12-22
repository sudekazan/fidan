import 'dart:convert';

import 'package:drift/native.dart';
import 'package:fidan/core/api/api.dart';
import 'package:fidan/core/notifications/notifications.dart';
import 'package:fidan/core/settings/settings.dart';
import 'package:fidan/core/theme/app_theme.dart';
import 'package:fidan/data/database/app_database.dart';
import 'package:fidan/features/coach/coach_screen.dart';
import 'package:fidan/features/pro/pro_controller.dart';
import 'package:fidan/features/timer/focus_timer.dart';
import 'package:fidan/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_notifications.dart';
import '../../helpers/fake_purchases.dart';
import '../../helpers/fake_server.dart';

void main() {
  final now = DateTime(2027, 1, 6, 15);
  late AppDatabase db;
  late FakeServer api;

  Future<Widget> app({required bool pro}) async {
    SharedPreferences.setMockInitialValues({
      'account.signedIn': true,
      'remoteConfig': jsonEncode({'coachEnabled': true}),
      if (pro) 'pro.status': jsonEncode({'active': true, 'kind': 'annual'}),
    });
    final prefs = await SharedPreferences.getInstance();
    return ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appDatabaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(() => now),
        focusNotificationsProvider.overrideWithValue(FakeNotifications()),
        purchaseGatewayProvider.overrideWithValue(FakePurchases()),
        fidanApiProvider.overrideWithValue(api),
        accountAvailableProvider.overrideWithValue(true),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const CoachScreen(),
      ),
    );
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    api = FakeServer();
  });
  tearDown(() => db.close());

  testWidgets('Pro değilse örnek ve Pro düğmesi görünür', (tester) async {
    await tester.pumpWidget(await app(pro: false));
    await settle(tester);
    expect(
      find.text('Study for the optimization final, week 3 slides'),
      findsOneWidget,
    );
    expect(find.text('Get Pro'), findsOneWidget);
    expect(find.text('Split into steps'), findsNothing);
  });

  testWidgets('görev bölünür, adımlar düzenlenebilir ve plan saklanır', (
    tester,
  ) async {
    await tester.pumpWidget(await app(pro: true));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'Finale çalış');
    await tester.tap(find.text('Split into steps'));
    await settle(tester);
    expect(api.lastTask, 'Finale çalış');
    expect(find.text('Summarize'), findsOneWidget);
    expect(find.text('Start the first step'), findsOneWidget);
    final plans = await tester.runAsync(() => db.select(db.coachPlans).get());
    expect(plans, hasLength(1));
    expect(jsonDecode(plans!.single.steps), api.planSteps);
  });

  testWidgets('günlük sınır dolunca koç yarın hazır der', (tester) async {
    api.coachError = CoachError.limit;
    await tester.pumpWidget(await app(pro: true));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'Finale çalış');
    await tester.tap(find.text('Split into steps'));
    await settle(tester);
    expect(find.text('Your coach will be ready again tomorrow.'), findsWidgets);
  });
}
