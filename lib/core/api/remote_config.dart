import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show immutable;

import '../settings/settings.dart';
import 'api.dart';

const _key = 'remoteConfig';

/// Sunucudaki uzaktan anahtarlar (`GET /config`). Son alınan değer cihazda
/// saklanır; sunucuya ulaşılamazsa o kullanılır.
@immutable
class RemoteConfig {
  const RemoteConfig({
    this.blockingEnabled = false,
    this.coachEnabled = false,
    this.coachDailyLimit = 20,
    this.termsUrl,
    this.privacyUrl,
  });

  final bool blockingEnabled;
  final bool coachEnabled;
  final int coachDailyLimit;

  /// Kullanım koşulları ve gizlilik politikası (Pro ekranında zorunlu).
  final String? termsUrl;
  final String? privacyUrl;

  factory RemoteConfig.fromJson(Map<String, dynamic> j) {
    String? url(Object? v) =>
        v is String && v.startsWith('https://') ? v : null;
    return RemoteConfig(
      blockingEnabled: j['blockingEnabled'] as bool? ?? false,
      coachEnabled: j['coachEnabled'] as bool? ?? false,
      coachDailyLimit: (j['coachDailyLimit'] as num?)?.toInt() ?? 20,
      termsUrl: url(j['termsUrl']),
      privacyUrl: url(j['privacyUrl']),
    );
  }
}

class RemoteConfigController extends Notifier<RemoteConfig> {
  @override
  RemoteConfig build() {
    final raw = ref.read(sharedPreferencesProvider).getString(_key);
    if (raw == null) return const RemoteConfig();
    try {
      return RemoteConfig.fromJson(
        (jsonDecode(raw) as Map).cast<String, dynamic>(),
      );
    } catch (_) {
      return const RemoteConfig();
    }
  }

  Future<void> refresh() async {
    if (!ref.read(accountAvailableProvider)) return;
    try {
      final j = await ref.read(fidanApiProvider).config();
      await ref.read(sharedPreferencesProvider).setString(_key, jsonEncode(j));
      state = RemoteConfig.fromJson(j);
    } catch (_) {
      // Sunucuya ulaşılamadı: son bilinen değer kalır.
    }
  }
}

/// Koç çalışıyor mu? Sunucu adresi yoksa ya da koç sunucuda kapalıysa değil.
final coachAvailableProvider = Provider<bool>(
  (ref) =>
      ref.watch(accountAvailableProvider) &&
      ref.watch(remoteConfigProvider).coachEnabled,
);

final remoteConfigProvider =
    NotifierProvider<RemoteConfigController, RemoteConfig>(
      RemoteConfigController.new,
    );
