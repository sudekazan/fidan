import 'package:flutter/foundation.dart';
import 'package:telemetrydecksdk/telemetrydecksdk.dart';

/// TelemetryDeck (belge: analitik kararı): kişisel veri yok, reklam kimliği
/// yok. Yalnızca derlemede kimlik verilirse açılır:
/// `--dart-define=TELEMETRYDECK_APP_ID=... --dart-define=TELEMETRYDECK_NAMESPACE=...`
const _appId = String.fromEnvironment('TELEMETRYDECK_APP_ID');
const _namespace = String.fromEnvironment('TELEMETRYDECK_NAMESPACE');

/// Gönderilen sinyaller. Yeni sinyal eklenince gizlilik etiketi gözden geçirilir.
enum Signal {
  onboardingCompleted('Onboarding.completed'),
  sessionCompleted('Session.completed'),
  sessionWithered('Session.withered'),
  signedIn('Account.signedIn'),
  paywallShown('Pro.paywallShown'),
  purchased('Pro.purchased');

  const Signal(this.type);
  final String type;
}

class Analytics {
  static bool _started = false;

  static Future<void> start() async {
    if (_appId.isEmpty || _namespace.isEmpty || _started) return;
    try {
      await Telemetrydecksdk.start(
        const TelemetryManagerConfiguration(
          appID: _appId,
          namespace: _namespace,
        ),
      );
      _started = true;
    } catch (e) {
      debugPrint('TelemetryDeck başlatılamadı: $e');
    }
  }

  /// [payload] yalnızca sayı ve tür gibi kişisel olmayan değerler taşır.
  static void send(Signal signal, [Map<String, Object>? payload]) {
    if (!_started) return;
    Telemetrydecksdk.send(
      signal.type,
      additionalPayload: payload,
    ).catchError((Object e) => debugPrint('TelemetryDeck: $e'));
  }
}
