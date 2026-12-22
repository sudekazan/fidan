import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Çökme raporu (Crashlytics). Firebase ayarı iOS'ta GoogleService-Info.plist
/// dosyasından okunur; dosya yoksa uygulama raporsuz çalışmaya devam eder.
/// Geliştirme derlemelerinde rapor gönderilmez.
abstract final class CrashReporting {
  static Future<void> start() async {
    try {
      await Firebase.initializeApp();
    } catch (_) {
      return;
    }
    final crashlytics = FirebaseCrashlytics.instance;
    await crashlytics.setCrashlyticsCollectionEnabled(!kDebugMode);
    FlutterError.onError = crashlytics.recordFlutterFatalError;
    PlatformDispatcher.instance.onError = (error, stack) {
      crashlytics.recordError(error, stack, fatal: true);
      return true;
    };
  }
}
