import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'api.dart';

/// Erişim ve yenileme anahtarları (iOS Anahtar Zinciri'nde).
abstract class TokenStore {
  Future<AuthTokens?> read();
  Future<void> save(AuthTokens tokens);
  Future<void> clear();
}

class SecureTokenStore implements TokenStore {
  static const _access = 'fidan.accessToken';
  static const _refresh = 'fidan.refreshToken';
  final _storage = const FlutterSecureStorage();

  @override
  Future<AuthTokens?> read() async {
    final a = await _storage.read(key: _access);
    final r = await _storage.read(key: _refresh);
    if (a == null || r == null) return null;
    return (accessToken: a, refreshToken: r);
  }

  @override
  Future<void> save(AuthTokens tokens) async {
    await _storage.write(key: _access, value: tokens.accessToken);
    await _storage.write(key: _refresh, value: tokens.refreshToken);
  }

  @override
  Future<void> clear() async {
    await _storage.delete(key: _access);
    await _storage.delete(key: _refresh);
  }
}

/// Testler için bellekte.
class MemoryTokenStore implements TokenStore {
  AuthTokens? tokens;

  @override
  Future<AuthTokens?> read() async => tokens;

  @override
  Future<void> save(AuthTokens t) async => tokens = t;

  @override
  Future<void> clear() async => tokens = null;
}
