import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show immutable;
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../../core/analytics.dart';
import '../../core/api/api.dart';
import '../../core/crash_reporting.dart';
import '../../core/rules/game_rules.dart';
import '../../core/settings/settings.dart';
import '../../data/database/app_database.dart';
import '../pro/pro_controller.dart';
import 'sync_service.dart';

const _signedInKey = 'account.signedIn';
const _nameKey = 'account.name';
const _userIdKey = 'account.userId';

typedef AppleCredential = ({
  String identityToken,
  String? authorizationCode,
  String? name,
});

/// Apple ile Giriş penceresi; testlerde sahtesi kullanılır.
abstract class AppleSignIn {
  /// Kullanıcı vazgeçerse null.
  Future<AppleCredential?> request();
}

class NativeAppleSignIn implements AppleSignIn {
  @override
  Future<AppleCredential?> request() async {
    try {
      // Yalnızca ad istenir; e-posta gerekmez.
      final c = await SignInWithApple.getAppleIDCredential(
        scopes: [AppleIDAuthorizationScopes.fullName],
      );
      final token = c.identityToken;
      if (token == null) return null;
      final name = [
        c.givenName,
        c.familyName,
      ].whereType<String>().where((s) => s.isNotEmpty).join(' ');
      return (
        identityToken: token,
        authorizationCode: c.authorizationCode,
        name: name.isEmpty ? null : name,
      );
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) return null;
      rethrow;
    }
  }
}

final appleSignInProvider = Provider<AppleSignIn>((ref) => NativeAppleSignIn());

@immutable
class AccountState {
  const AccountState({
    this.signedIn = false,
    this.name,
    this.lastBackupAt,
    this.busy = false,
    this.failed = false,
  });

  final bool signedIn;

  /// Apple yalnızca ilk girişte adı verir; yoksa boş.
  final String? name;
  final DateTime? lastBackupAt;

  /// Giriş ya da yedekleme sürüyor.
  final bool busy;

  /// Son yedekleme denemesi başarısız (internet yok ya da sunucu hatası).
  final bool failed;

  AccountState copyWith({
    bool? signedIn,
    String? Function()? name,
    DateTime? Function()? lastBackupAt,
    bool? busy,
    bool? failed,
  }) => AccountState(
    signedIn: signedIn ?? this.signedIn,
    name: name != null ? name() : this.name,
    lastBackupAt: lastBackupAt != null ? lastBackupAt() : this.lastBackupAt,
    busy: busy ?? this.busy,
    failed: failed ?? this.failed,
  );
}

enum SignInResult { signedIn, canceled, failed }

class AccountController extends Notifier<AccountState> {
  SyncService get _sync => ref.read(syncServiceProvider);
  ErrorLog get _log => ref.read(errorLogProvider);

  @override
  AccountState build() {
    final p = ref.watch(sharedPreferencesProvider);
    return AccountState(
      signedIn: p.getBool(_signedInKey) ?? false,
      name: p.getString(_nameKey),
      lastBackupAt: ref.read(syncServiceProvider).lastBackupAt,
    );
  }

  Future<SignInResult> signIn() async {
    final AppleCredential? cred;
    try {
      cred = await ref.read(appleSignInProvider).request();
    } catch (e) {
      _log('Apple ile giriş', e);
      return SignInResult.failed;
    }
    if (cred == null) return SignInResult.canceled;
    state = state.copyWith(busy: true);
    final String userId;
    try {
      userId = await ref
          .read(fidanApiProvider)
          .signInWithApple(
            identityToken: cred.identityToken,
            authorizationCode: cred.authorizationCode,
          );
    } catch (e) {
      _log('Sunucuya giriş', e);
      state = state.copyWith(busy: false);
      return SignInResult.failed;
    }
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_signedInKey, true);
    await prefs.setString(_userIdKey, userId);
    // Abonelik sunucudaki kullanıcıya bağlanır (webhook bu kimliği görür).
    try {
      await ref.read(purchaseGatewayProvider).logIn(userId);
      await ref.read(proProvider.notifier).refresh();
    } catch (e) {
      // Bilerek durdurmaz: giriş yapıldı, yalnızca abonelik eşlenemedi.
      _log('Mağaza hesabını eşleme', e);
    }
    if (cred.name != null) await prefs.setString(_nameKey, cred.name!);
    state = state.copyWith(
      signedIn: true,
      name: cred.name == null ? null : () => cred!.name,
      busy: false,
    );
    Analytics.send(Signal.signedIn);
    // Giriş yapılınca cihazdaki tüm veri sunucuya yüklenir.
    await backup();
    return SignInResult.signedIn;
  }

  /// Şimdi yedekle. Başarılıysa true.
  Future<bool> backup() async {
    if (!state.signedIn || state.busy) return false;
    state = state.copyWith(busy: true);
    try {
      if (await _sync.sync()) await _skipOldLevels();
      state = state.copyWith(
        busy: false,
        failed: false,
        lastBackupAt: () => _sync.lastBackupAt,
      );
      return true;
    } on SignedOutException {
      await _clearLocalSession();
      return false;
    } catch (e) {
      _log('Yedekleme', e);
      state = state.copyWith(busy: false, failed: true);
      return false;
    }
  }

  /// Sunucudan gelen seviye yeni kazanılmadı; çiftlikte kutlanmasın.
  Future<void> _skipOldLevels() async {
    final db = ref.read(appDatabaseProvider);
    final p = await db.select(db.userProgress).getSingle();
    await ref
        .read(settingsProvider.notifier)
        .update(
          ref.read(settingsProvider).copyWith(farmLevelSeen: levelForXp(p.xp)),
        );
  }

  /// Arka planda sessiz yedekleme (seans sonu, açılış, çiftlik değişince).
  Future<void> backupQuietly() async {
    if (state.signedIn) await backup();
  }

  /// Çıkış: cihazdaki veriler kalır.
  Future<void> signOut() => _clearLocalSession();

  /// Hesabı sil: sunucudaki tüm veriler silinir, Apple izni geri alınır.
  /// Cihazdaki verileri silmek ayrıca `resetLocalData` ile yapılır.
  Future<bool> deleteAccount() async {
    state = state.copyWith(busy: true);
    try {
      await ref.read(fidanApiProvider).deleteAccount();
    } on SignedOutException {
      // Oturum zaten geçersiz: sunucuya ulaşılamadı sayılır.
      state = state.copyWith(busy: false);
      return false;
    } catch (e) {
      _log('Hesap silme', e);
      state = state.copyWith(busy: false);
      return false;
    }
    await _clearLocalSession();
    return true;
  }

  Future<void> _clearLocalSession() async {
    await ref.read(tokenStoreProvider).clear();
    await _sync.forget();
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.remove(_signedInKey);
    await prefs.remove(_nameKey);
    await prefs.remove(_userIdKey);
    try {
      await ref.read(purchaseGatewayProvider).logOut();
    } catch (e) {
      // Bilerek durdurmaz: mağazaya ulaşılamasa da çıkış tamamlanır.
      _log('Mağaza hesabından çıkış', e);
    }
    state = const AccountState();
  }
}

final accountProvider = NotifierProvider<AccountController, AccountState>(
  AccountController.new,
);
