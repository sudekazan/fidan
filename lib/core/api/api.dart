import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'token_store.dart';

/// Sunucu adresi derlemede verilir:
/// `--dart-define=FIDAN_API_URL=https://api.ornek.com`.
/// Boşsa hesap ve yedekleme özellikleri görünmez.
const apiBaseUrl = String.fromEnvironment('FIDAN_API_URL');

typedef AuthTokens = ({String accessToken, String refreshToken});

/// Sunucudan gelen değişiklik sayfası.
typedef PullPage = ({
  List<Map<String, dynamic>> changes,
  int cursor,
  bool hasMore,
});

/// Sunucunun 401 dönmesi: oturum geçersiz (yeniden giriş gerekir).
class SignedOutException implements Exception {}

enum CoachError { limit, proRequired, disabled, failed }

/// Koç isteği yapılamadı.
class CoachException implements Exception {
  const CoachException(this.error);
  final CoachError error;
}

typedef WeeklyReview = ({String comment, String tip});

/// Fidan sunucusu (fidan-server). Testlerde sahtesi kullanılır.
abstract class FidanApi {
  /// Girişi yapar, anahtarları saklar; sunucudaki kullanıcı kimliğini döner.
  Future<String> signInWithApple({
    required String identityToken,
    String? authorizationCode,
  });
  Future<PullPage> pull(int since);

  /// Kayıtları gönderir: `{table, id, data, updatedAt, deletedAt}`.
  Future<void> push(List<Map<String, dynamic>> changes);
  Future<void> deleteAccount();

  /// Uzaktan ayarlar (`GET /config`, giriş gerekmez).
  Future<Map<String, dynamic>> config();

  /// Görevi 25 dakikalık adımlara böler (Pro).
  Future<List<String>> coachPlan(String task, String lang);

  /// Geçen haftanın yorumu (Pro); haftada bir üretilir.
  Future<WeeklyReview> coachWeekly(
    DateTime weekStart,
    String lang,
    Map<String, Object?> stats,
  );
}

class DioFidanApi implements FidanApi {
  DioFidanApi(this._tokens, {String baseUrl = apiBaseUrl, Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: baseUrl,
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 30),
              contentType: Headers.jsonContentType,
            ),
          );

  final TokenStore _tokens;
  final Dio _dio;

  @override
  Future<String> signInWithApple({
    required String identityToken,
    String? authorizationCode,
  }) async {
    final r = await _dio.post<Map<String, dynamic>>(
      '/auth/apple',
      data: {
        'identityToken': identityToken,
        'authorizationCode': ?authorizationCode,
      },
    );
    await _tokens.save(_parse(r.data!));
    return r.data!['userId'] as String;
  }

  AuthTokens _parse(Map<String, dynamic> j) => (
    accessToken: j['accessToken'] as String,
    refreshToken: j['refreshToken'] as String,
  );

  /// Giriş gerektiren istek; erişim anahtarı dolduysa bir kez yeniler.
  Future<Response<T>> _authed<T>(
    Future<Response<T>> Function(Options o) send,
  ) async {
    final tokens = await _tokens.read();
    if (tokens == null) throw SignedOutException();
    try {
      return await send(_bearer(tokens.accessToken));
    } on DioException catch (e) {
      if (e.response?.statusCode != 401) rethrow;
    }
    final fresh = await _refresh(tokens.refreshToken);
    try {
      return await send(_bearer(fresh.accessToken));
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) throw SignedOutException();
      rethrow;
    }
  }

  Options _bearer(String token) =>
      Options(headers: {'authorization': 'Bearer $token'});

  Future<AuthTokens> _refresh(String refreshToken) async {
    try {
      final r = await _dio.post<Map<String, dynamic>>(
        '/auth/refresh',
        data: {'refreshToken': refreshToken},
      );
      final tokens = _parse(r.data!);
      await _tokens.save(tokens);
      return tokens;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) throw SignedOutException();
      rethrow;
    }
  }

  @override
  Future<PullPage> pull(int since) async {
    final r = await _authed(
      (o) => _dio.get<Map<String, dynamic>>(
        '/sync',
        queryParameters: {'since': since},
        options: o,
      ),
    );
    final j = r.data!;
    return (
      changes: [
        for (final c in j['changes'] as List)
          (c as Map).cast<String, dynamic>(),
      ],
      cursor: (j['cursor'] as num).toInt(),
      hasMore: j['hasMore'] as bool,
    );
  }

  @override
  Future<void> push(List<Map<String, dynamic>> changes) async {
    await _authed(
      (o) => _dio.post<Map<String, dynamic>>(
        '/sync',
        data: {'changes': changes},
        options: o,
      ),
    );
  }

  Future<T> _coach<T>(Future<T> Function() send) async {
    try {
      return await send();
    } on DioException catch (e) {
      throw CoachException(switch (e.response?.statusCode) {
        429 => CoachError.limit,
        403 => CoachError.proRequired,
        503 => CoachError.disabled,
        _ => CoachError.failed,
      });
    }
  }

  @override
  Future<List<String>> coachPlan(String task, String lang) => _coach(() async {
    final r = await _authed(
      (o) => _dio.post<Map<String, dynamic>>(
        '/coach/plan',
        data: {'task': task, 'lang': lang},
        options: o,
      ),
    );
    return [for (final s in r.data!['steps'] as List) s as String];
  });

  @override
  Future<WeeklyReview> coachWeekly(
    DateTime weekStart,
    String lang,
    Map<String, Object?> stats,
  ) => _coach(() async {
    final d = weekStart;
    final day =
        '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    final r = await _authed(
      (o) => _dio.post<Map<String, dynamic>>(
        '/coach/weekly',
        data: {'weekStart': day, 'lang': lang, 'stats': stats},
        options: o,
      ),
    );
    return (
      comment: r.data!['comment'] as String,
      tip: r.data!['tip'] as String,
    );
  });

  @override
  Future<Map<String, dynamic>> config() async {
    final r = await _dio.get<Map<String, dynamic>>('/config');
    return r.data!;
  }

  @override
  Future<void> deleteAccount() async {
    await _authed(
      (o) => _dio.delete<Map<String, dynamic>>('/account', options: o),
    );
  }
}

final tokenStoreProvider = Provider<TokenStore>((ref) => SecureTokenStore());

final fidanApiProvider = Provider<FidanApi>(
  (ref) => DioFidanApi(ref.watch(tokenStoreProvider)),
);

/// Sunucu adresi verilmiş mi? (Hesap satırları buna göre görünür.)
final accountAvailableProvider = Provider<bool>((ref) => apiBaseUrl.isNotEmpty);
