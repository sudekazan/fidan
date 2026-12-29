import 'package:drift/native.dart';
import 'package:fidan/core/api/api.dart';
import 'package:fidan/core/api/token_store.dart';
import 'package:fidan/core/crash_reporting.dart';
import 'package:fidan/core/rules/game_rules.dart';
import 'package:fidan/core/settings/settings.dart';
import 'package:fidan/data/database/app_database.dart';
import 'package:fidan/features/account/account_controller.dart';
import 'package:fidan/features/pro/pro_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_purchases.dart';
import '../../helpers/fake_server.dart';

class FakeApi extends FakeServer {
  FakeApi(this.tokens);
  final MemoryTokenStore tokens;
  var deleted = false;

  /// Doluysa her istek bu hatayı verir.
  Object? error;

  @override
  Future<PullPage> pull(int since) async {
    if (error case final e?) throw e;
    return super.pull(since);
  }

  @override
  Future<String> signInWithApple({
    required String identityToken,
    String? authorizationCode,
  }) async {
    if (error case final e?) throw e;
    final t = (accessToken: 'a', refreshToken: 'r');
    await tokens.save(t);
    return 'user-1';
  }

  @override
  Future<void> deleteAccount() async {
    if (error case final e?) throw e;
    deleted = true;
  }
}

/// Mağaza hesabı eşlenemiyor.
class BrokenPurchases extends FakePurchases {
  @override
  Future<void> logIn(String userId) async => throw StateError('logIn');
  @override
  Future<void> logOut() async => throw StateError('logOut');
}

class FakeApple implements AppleSignIn {
  AppleCredential? next;
  Object? error;
  @override
  Future<AppleCredential?> request() async {
    if (error case final e?) throw e;
    return next;
  }
}

void main() {
  late ProviderContainer container;
  late FakeApi api;
  late FakeApple apple;
  late MemoryTokenStore tokens;
  late FakePurchases purchases;
  late List<String> notes;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    tokens = MemoryTokenStore();
    api = FakeApi(tokens);
    apple = FakeApple();
    purchases = FakePurchases();
    notes = [];
    container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appDatabaseProvider.overrideWithValue(db),
        tokenStoreProvider.overrideWithValue(tokens),
        fidanApiProvider.overrideWithValue(api),
        appleSignInProvider.overrideWithValue(apple),
        purchaseGatewayProvider.overrideWith((ref) => purchases),
        errorLogProvider.overrideWithValue((where, _) => notes.add(where)),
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

  group('hatalar not edilir', () {
    setUp(
      () => apple.next = (
        identityToken: 'tok',
        authorizationCode: null,
        name: null,
      ),
    );

    test('Apple penceresi hatası', () async {
      apple.error = StateError('apple');
      expect(await ctrl().signIn(), SignInResult.failed);
      expect(notes, ['Apple ile giriş']);
    });

    test('sunucuya giriş hatası', () async {
      api.error = StateError('sunucu');
      expect(await ctrl().signIn(), SignInResult.failed);
      expect(notes, ['Sunucuya giriş']);
    });

    test('mağaza eşlenemezse giriş ve çıkış yine tamamlanır', () async {
      purchases = BrokenPurchases();
      expect(await ctrl().signIn(), SignInResult.signedIn);
      expect(state().signedIn, isTrue);
      expect(notes, ['Mağaza hesabını eşleme']);

      await ctrl().signOut();
      expect(state().signedIn, isFalse);
      expect(notes.last, 'Mağaza hesabından çıkış');
    });

    test('yedekleme ve hesap silme hatası', () async {
      await ctrl().signIn();
      api.error = StateError('sunucu');
      expect(await ctrl().backup(), isFalse);
      expect(state().failed, isTrue);
      expect(await ctrl().deleteAccount(), isFalse);
      expect(notes, ['Yedekleme', 'Hesap silme']);
    });

    test('vazgeçme ve süresi dolan oturum hata sayılmaz', () async {
      apple.next = null;
      await ctrl().signIn();
      apple.next = (identityToken: 't', authorizationCode: null, name: null);
      await ctrl().signIn();
      api.error = SignedOutException();
      expect(await ctrl().backup(), isFalse);
      expect(notes, isEmpty);
    });
  });
}
