import 'package:drift/native.dart';
import 'package:fidan/core/notifications/notifications.dart';
import 'package:fidan/core/settings/settings.dart';
import 'package:fidan/core/theme/app_theme.dart';
import 'package:fidan/data/database/app_database.dart';
import 'package:fidan/data/repositories/session_repository.dart';
import 'package:fidan/features/timer/focus_controller.dart';
import 'package:fidan/features/timer/focus_screen.dart';
import 'package:fidan/features/timer/focus_timer.dart';
import 'package:fidan/l10n/l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_notifications.dart';

/// Durumu testin verdiği denetleyici.
class _FakeFocus extends FocusController {
  int breakStarts = 0;

  @override
  FocusState build() => const FocusState();

  @override
  Future<void> restore() async {}

  @override
  Future<void> startBreak() async => breakStarts++;

  void show(FocusState next) => state = next;
}

void main() {
  final start = DateTime(2026, 12, 21, 10);
  final session = Session(
    id: 's1',
    startedAt: start,
    mode: SessionMode.pomodoro,
    plannedSeconds: 25 * 60,
    actualSeconds: 25 * 60,
    status: SessionStatus.running,
    speciesId: 'cam',
    coinsEarned: 0,
    cycleIndex: 0,
    blockingUsed: false,
    createdAt: start,
    updatedAt: start,
  );
  final timer = FocusTimer.start(start, planned: const Duration(minutes: 25));
  final result = SessionResult(session: session, plantedTree: true, coins: 6);

  final focusing = FocusState(
    phase: FocusPhase.focusing,
    session: session,
    timer: timer,
  );
  final completed = FocusState(phase: FocusPhase.completed, result: result);
  final withered = FocusState(phase: FocusPhase.withered, result: result);
  final onBreak = FocusState(phase: FocusPhase.onBreak, timer: timer);

  Future<_FakeFocus> open(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final focus = _FakeFocus();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(
            () => start.add(const Duration(minutes: 5)),
          ),
          focusNotificationsProvider.overrideWithValue(FakeNotifications()),
          focusControllerProvider.overrideWith(() => focus),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const FocusScreen(),
        ),
      ),
    );
    await tester.pump();
    return focus;
  }

  /// Beklenti tutmasa da ekranı kapatır; açık kalan drift akışları testi
  /// bitirmez.
  void screenTest(
    String name,
    Future<void> Function(WidgetTester tester, _FakeFocus focus) body,
  ) => testWidgets(name, (tester) async {
    final focus = await open(tester);
    try {
      await body(tester, focus);
    } finally {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    }
  });

  screenTest('ekranlar arası geçişte eski ekran hata vermez', (
    tester,
    focus,
  ) async {
    final steps = [
      focusing,
      completed,
      onBreak,
      focusing,
      withered,
      const FocusState(),
      focusing,
      completed,
      const FocusState(),
      onBreak,
      const FocusState(),
    ];
    for (final (i, step) in steps.indexed) {
      focus.show(step);
      // Geçişin ortası: eski ve yeni ekran birlikte çizilir.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull, reason: 'adım $i: ${step.phase}');
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.takeException(), isNull, reason: 'adım $i: ${step.phase}');
    }
  });

  screenTest('kaybolan ekranın düğmesi dokunuş almaz', (tester, focus) async {
    focus.show(completed);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final button = find.text('Start 5-min break');
    await tester.ensureVisible(button);
    await tester.pump();
    final at = tester.getCenter(button);
    await tester.tapAt(at);
    expect(focus.breakStarts, 1);

    focus.show(focusing);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(button, findsOneWidget);
    await tester.tapAt(at);
    expect(focus.breakStarts, 1);
    await tester.pump(const Duration(milliseconds: 400));
  });
}
