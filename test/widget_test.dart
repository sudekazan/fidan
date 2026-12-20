import 'package:drift/native.dart';
import 'package:flutter/widgets.dart' show SizedBox;
import 'package:fidan/core/app.dart';
import 'package:fidan/core/notifications/notifications.dart';
import 'package:fidan/core/settings/settings.dart';
import 'package:fidan/data/database/app_database.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_notifications.dart';

void main() {
  testWidgets('Uygulama Odak ekranında açılır', (tester) async {
    SharedPreferences.setMockInitialValues({'onboarding.done': true});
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
    expect(find.text('Start focusing'), findsOneWidget);
    expect(find.text('Focus'), findsOneWidget);
    // Drift akışlarını kapat.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
