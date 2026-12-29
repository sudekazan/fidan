import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Kullanıcıyı durdurmayan bir hatayı not eder. [where] hatanın yeridir.
typedef ErrorLog = void Function(String where, Object error);

/// Testlerde notları toplayan sahtesi kullanılır.
final errorLogProvider = Provider<ErrorLog>((ref) => CrashReporting.log);

/// Çökme raporu (Crashlytics). Firebase ayarı iOS'ta GoogleService-Info.plist
/// dosyasından okunur; dosya yoksa uygulama raporsuz çalışmaya devam eder.
/// Geliştirme derlemelerinde rapor gönderilmez.
abstract final class CrashReporting {
  static var _started = false;

  static Future<void> start() async {
    try {
      await Firebase.initializeApp();
    } catch (_) {
      return;
    }
    _started = true;
    final crashlytics = FirebaseCrashlytics.instance;
    await crashlytics.setCrashlyticsCollectionEnabled(!kDebugMode);
    FlutterError.onError = crashlytics.recordFlutterFatalError;
    PlatformDispatcher.instance.onError = (error, stack) {
      crashlytics.recordError(error, stack, fatal: true);
      return true;
    };
  }

  /// Hatayı çökme raporunun notlarına ekler. Not tek başına gönderilmez,
  /// ancak uygulama sonradan çökerse raporla birlikte gider.
  static void log(String where, Object error) {
    final note = '$where: ${describe(error)}';
    if (kDebugMode) debugPrint(note);
    if (_started) FirebaseCrashlytics.instance.log(note).ignore();
  }

  /// Hatanın yalnızca türü: iletisinde kullanıcı verisi olabilir.
  @visibleForTesting
  static String describe(Object error) => switch (error) {
    DioException(:final type, :final response) =>
      'DioException ${type.name} ${response?.statusCode ?? '-'}',
    _ => '${error.runtimeType}',
  };
}
