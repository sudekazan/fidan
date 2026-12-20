import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:fidan/core/settings/settings.dart';
import 'package:fidan/core/theme/app_theme.dart';
import 'package:fidan/data/database/app_database.dart';
import 'package:fidan/data/repositories/forest_repository.dart';
import 'package:fidan/features/forest/collection_sheet.dart';
import 'package:fidan/features/forest/forest_screen.dart';
import 'package:fidan/features/forest/session_detail_sheet.dart';
import 'package:fidan/features/timer/focus_timer.dart';
import 'package:fidan/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final now = DateTime(2026, 12, 17, 15);
  late AppDatabase db;
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    db = AppDatabase(NativeDatabase.memory());
  });

  Future<Session> add(WidgetTester tester, SessionStatus status) async {
    final id = newId();
    await tester.runAsync(
      () => db
          .into(db.sessions)
          .insert(
            SessionsCompanion.insert(
              id: Value(id),
              startedAt: now.subtract(const Duration(hours: 2)),
              endedAt: Value(now.subtract(const Duration(hours: 1))),
              mode: SessionMode.pomodoro,
              status: status,
              speciesId: 'cam',
              actualSeconds: const Value(1500),
            ),
          ),
    );
    return (await tester.runAsync(
      () => (db.select(db.sessions)..where((s) => s.id.equals(id))).getSingle(),
    ))!;
  }

  Widget app(Widget home) => ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      appDatabaseProvider.overrideWithValue(db),
      clockProvider.overrideWithValue(() => now),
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
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(db.close);
  }

  testWidgets('özet kartları, dönem seçici ve yıl görünümü', (tester) async {
    await add(tester, SessionStatus.completed);
    await add(tester, SessionStatus.completed);
    await add(tester, SessionStatus.withered);
    await tester.pumpWidget(app(const ForestScreen()));
    await settle(tester);

    expect(find.text('Dec 13–19'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('50 min'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Forest: 2 trees, 1 withered'),
      findsOneWidget,
    );

    await tester.tap(find.text('Day'));
    await settle(tester);
    expect(find.text('Thu, Dec 17'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);

    // Bugünden sonrasına gidilemez.
    final next = tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, Icons.chevron_right_rounded),
    );
    expect(next.onPressed, isNull);

    await tester.tap(find.text('Year'));
    await settle(tester);
    expect(find.text('Dec'), findsOneWidget);
    await tester.ensureVisible(find.text('Dec'));
    await tester.pump();
    await tester.tap(find.text('Dec'));
    await settle(tester);
    expect(find.text('December 2026'), findsOneWidget);

    await close(tester);
  });

  testWidgets('kuru ağaç detayı: coin yetmezse temizlenmez', (tester) async {
    final s = await add(tester, SessionStatus.withered);
    await tester.pumpWidget(
      app(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showSessionDetail(context, ForestTree(s)),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await settle(tester);
    expect(find.text('Withered tree'), findsOneWidget);
    expect(find.text('25 min'), findsOneWidget);
    expect(find.text('No tag'), findsOneWidget);
    await tester.tap(find.text('Clear for 20 coins'));
    await settle(tester);
    expect(find.text('You need 20 coins to clear it.'), findsOneWidget);
    await close(tester);
  });

  testWidgets('koleksiyon: hikâyeler, açık tür ve fiyatlar', (tester) async {
    await tester.pumpWidget(
      app(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showCollection(context),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await settle(tester);
    expect(find.text('Tree collection'), findsOneWidget);
    expect(find.text('Unlocked'), findsOneWidget); // yalnızca çam
    expect(find.textContaining('Pine forests'), findsOneWidget);
    expect(find.text('Unlock for 30 coins'), findsOneWidget);
    await close(tester);
  });
}
