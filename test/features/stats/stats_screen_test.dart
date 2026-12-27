import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:fidan/core/settings/settings.dart';
import 'package:fidan/core/theme/app_theme.dart';
import 'package:fidan/data/database/app_database.dart';
import 'package:fidan/features/pro/pro_controller.dart';
import 'package:fidan/features/stats/stats_screen.dart';
import 'package:fidan/features/timer/focus_timer.dart';
import 'package:fidan/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  Widget app({bool store = true}) => ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      appDatabaseProvider.overrideWithValue(db),
      clockProvider.overrideWithValue(() => now),
      if (store) purchaseGatewayProvider.overrideWithValue(FakePurchases()),
    ],
    child: MaterialApp(
      theme: AppTheme.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const Scaffold(body: StatsScreen()),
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

  testWidgets('hiç seans yoksa boş durum', (tester) async {
    await tester.pumpWidget(app());
    await settle(tester);
    expect(
      find.text('Complete your first session to see your stats here.'),
      findsOneWidget,
    );
    await close(tester);
  });

  testWidgets('yarım hafta, geçen haftanın aynı gününe kadar kıyaslanır', (
    tester,
  ) async {
    await tester.runAsync(() async {
      // Bu hafta 30 dk; geçen hafta aynı güne kadar 30, cumartesi 60 dk daha.
      for (final (day, minutes) in [(14, 30), (7, 30), (12, 60)]) {
        final start = DateTime(2026, 12, day, 9);
        await db
            .into(db.sessions)
            .insert(
              SessionsCompanion.insert(
                startedAt: start,
                endedAt: Value(start.add(Duration(minutes: minutes))),
                mode: SessionMode.pomodoro,
                status: SessionStatus.completed,
                speciesId: 'cam',
                actualSeconds: Value(minutes * 60),
              ),
            );
      }
    });
    await tester.pumpWidget(app());
    await settle(tester);
    expect(find.text('+0% vs before'), findsOneWidget);
    await close(tester);
  });

  testWidgets('özet kartları ve grafik başlıkları', (tester) async {
    await tester.runAsync(() async {
      for (var i = 0; i < 6; i++) {
        await db
            .into(db.sessions)
            .insert(
              SessionsCompanion.insert(
                startedAt: DateTime(2026, 12, 13 + i % 5, 9),
                endedAt: Value(DateTime(2026, 12, 13 + i % 5, 9, 30)),
                mode: SessionMode.pomodoro,
                status: i == 5
                    ? SessionStatus.withered
                    : SessionStatus.completed,
                speciesId: 'cam',
                actualSeconds: const Value(1800),
              ),
            );
      }
    });
    await tester.pumpWidget(app());
    await settle(tester);
    // Hafta 13–19 Aralık: 5 tamamlanan × 30 dk.
    expect(find.text('2 h 30 min'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.text('83% finished'), findsOneWidget);
    expect(find.text('Focus over time'), findsOneWidget);
    expect(find.text('By tag'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Most productive hours'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Most productive hours'), findsOneWidget);
    // Satın alınamıyorsa Pro'ya götüren bölümler görünmez.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(app(store: false));
    await settle(tester);
    expect(find.text('By tag', skipOffstage: false), findsOneWidget);
    expect(find.text('Get Pro', skipOffstage: false), findsNothing);
    expect(find.text('Export CSV', skipOffstage: false), findsNothing);
    await close(tester);
  });
}
