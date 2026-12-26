import 'package:drift/native.dart';
import 'package:fidan/core/api/api.dart';
import 'package:fidan/core/api/token_store.dart';
import 'package:fidan/core/rules/game_rules.dart';
import 'package:fidan/core/settings/settings.dart';
import 'package:fidan/data/database/app_database.dart';
import 'package:fidan/features/account/account_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_server.dart';

class FakeApi extends FakeServer {
  FakeApi(this.tokens);
  final MemoryTokenStore tokens;
  var deleted = false;

  @override
  Future<String> signInWithApple({
    required String identityToken,
    String? authorizationCode,
  }) async {
    final t = (accessToken: 'a', refreshToken: 'r');
    await tokens.save(t);
    return 'user-1';
  }

  @override
  Future<void> deleteAccount() async => deleted = true;
}

class FakeApple implements AppleSignIn {
  AppleCredential? next;
  @override
  Future<AppleCredential?> request() async => next;
}

void main() {
  late ProviderContainer container;
  late FakeApi api;
  late FakeApple apple;
  late MemoryTokenStore tokens;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    tokens = MemoryTokenStore();
    api = FakeApi(tokens);
    apple = FakeApple();
    container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appDatabaseProvider.overrideWithValue(db),
        tokenStoreProvider.overrideWithValue(tokens),
        fidanApiProvider.overrideWithValue(api),
        appleSignInProvider.overrideWithValue(apple),
      ],
    );
    addTearDown(container.dispose);
  });

  AccountController ctrl() => container.read(accountProvider.notifier);
  AccountState state() => container.read(accountProvider);

  test('vazgeçilen giriş bir şey değiştirmez', () async {
    expect(await ctrl().signIn(), SignInResult.canceled);
    expect(state().signedIn, isFalse);
  });

  test(
    'giriş: ad saklanır, tüm veri yüklenir; çıkışta oturum silinir',
    () async {
      apple.next = (
        identityToken: 'tok',
        authorizationCode: 'c',
        name: 'Sude K',
      );
      expect(await ctrl().signIn(), SignInResult.signedIn);
      expect(state().signedIn, isTrue);
      expect(state().name, 'Sude K');
      expect(state().lastBackupAt, isNotNull);
      expect(api.rows, isNotEmpty);

      await ctrl().signOut();
      expect(state().signedIn, isFalse);
      expect(await tokens.read(), isNull);
    },
  );

  test('hesap silme sunucuya gider ve oturumu kapatır', () async {
    apple.next = (identityToken: 'tok', authorizationCode: null, name: null);
    await ctrl().signIn();
    expect(await ctrl().deleteAccount(), isTrue);
    expect(api.deleted, isTrue);
    expect(state().signedIn, isFalse);
  });

  test('yedekten gelen seviye yeni kazanılmış gibi kutlanmaz', () async {
    apple.next = (identityToken: 'tok', authorizationCode: null, name: null);
    final at = DateTime(2026, 12, 20).toUtc();
    api.rows['user_progress/progress'] = {
      'table': 'user_progress',
      'id': 'progress',
      'updatedAt': at.toIso8601String(),
      'deletedAt': null,
      'seq': ++api.seq,
      'data': {
        ...(await container
                .read(appDatabaseProvider)
                .select(container.read(appDatabaseProvider).userProgress)
                .getSingle())
            .toJson(),
        'xp': totalXpForLevel(8),
      },
    };
    await ctrl().signIn();
    expect(container.read(settingsProvider).farmLevelSeen, 8);
  });
}
