import 'dart:async';

import 'package:drift/native.dart';
import 'package:fidan/core/settings/settings.dart';
import 'package:fidan/data/database/app_database.dart';
import 'package:fidan/data/repositories/farm_repository.dart';
import 'package:fidan/features/account/account_controller.dart';
import 'package:fidan/features/account/farm_backup.dart';
import 'package:fidan/features/farm/farm_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Account extends AccountController {
  _Account(this.signedIn);
  final bool signedIn;
  var backups = 0;

  @override
  AccountState build() => AccountState(signedIn: signedIn);

  @override
  Future<void> backupQuietly() async => backups++;
}

void main() {
  Future<int> play(WidgetTester tester, {required bool signedIn}) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    final farms = StreamController<FarmState>();
    final account = _Account(signedIn);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          farmProvider.overrideWith((ref) => farms.stream),
          accountProvider.overrideWith(() => account),
        ],
        child: Consumer(
          builder: (context, ref, _) {
            ref.watch(farmBackupProvider);
            return const SizedBox();
          },
        ),
      ),
    );
    farms.add(const FarmState());
    await tester.pump();
    await tester.pump(farmBackupDelay * 2);
    expect(account.backups, 0, reason: 'yüklenen çiftlik değişiklik değildir');

    // Arka arkaya üç değişiklik tek yedekte toplanır.
    for (var k = 1; k <= 3; k++) {
      farms.add(FarmState(coins: k));
      await tester.pump(const Duration(seconds: 3));
    }
    expect(account.backups, 0);
    await tester.pump(farmBackupDelay);
    final count = account.backups;
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(() async {
      unawaited(farms.close());
      await db.close();
    });
    return count;
  }

  testWidgets('çiftlik değişince kısa süre sonra bir kez yedeklenir', (
    tester,
  ) async {
    expect(await play(tester, signedIn: true), 1);
  });

  testWidgets('girişsizken yedeklenmez', (tester) async {
    expect(await play(tester, signedIn: false), 0);
  });
}
