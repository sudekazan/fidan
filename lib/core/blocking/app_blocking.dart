import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/remote_config.dart';
import '../settings/settings.dart';

/// Ücretsiz kullanıcı en fazla 3 uygulama seçer, kategori seçemez (belge 13).
const freeBlockedApps = 3;

/// Kronometrede bitiş zamanı yok: kalkan en geç bu süre sonra kendiliğinden
/// kalkar (uygulama kapatılsa bile takılı kalmasın diye).
const stopwatchShieldLimit = Duration(hours: 4);

/// Seçilen uygulama, kategori ve site sayıları (Apple adlarını vermez).
@immutable
class BlockingSelection {
  const BlockingSelection({
    this.apps = 0,
    this.categories = 0,
    this.domains = 0,
  });

  factory BlockingSelection.fromMap(Map<Object?, Object?>? m) =>
      BlockingSelection(
        apps: (m?['apps'] as int?) ?? 0,
        categories: (m?['categories'] as int?) ?? 0,
        domains: (m?['domains'] as int?) ?? 0,
      );

  final int apps;
  final int categories;
  final int domains;

  bool get isEmpty => apps == 0 && categories == 0 && domains == 0;

  /// Ücretsiz sınıra uyuyor mu?
  bool fitsFree() => categories == 0 && apps + domains <= freeBlockedApps;

  @override
  bool operator ==(Object other) =>
      other is BlockingSelection &&
      other.apps == apps &&
      other.categories == categories &&
      other.domains == domains;

  @override
  int get hashCode => Object.hash(apps, categories, domains);
}

typedef BlockingStatus = ({bool authorized, BlockingSelection selection});

/// Engel ekranının metni ve renkleri (ARGB). Eklenti bunları okur.
typedef ShieldLook = ({
  String title,
  String subtitle,
  String button,
  int background,
  int text,
  int accent,
});

/// Screen Time ile uygulama engelleme (iOS yerel kodu, "fidan/app_blocking").
abstract class AppBlocking {
  bool get supported;
  Future<BlockingStatus> status();
  Future<bool> requestAuthorization();

  /// iOS seçicisini açar; vazgeçilirse null. Seçim [commit] ile saklanır.
  Future<BlockingSelection?> pick({
    required String title,
    required String cancel,
    required String done,
  });

  /// Son seçimi sakla ([keep]) ya da at; saklı seçimi döner.
  Future<BlockingSelection> commit({required bool keep});
  Future<void> setShieldLook(ShieldLook look);

  /// Kalkanı [until] zamanına kadar açar; seçim yoksa false.
  Future<bool> startShield(DateTime until);
  Future<void> stopShield();
}

class NativeAppBlocking implements AppBlocking {
  static const _channel = MethodChannel('fidan/app_blocking');

  @override
  bool get supported => !kIsWeb && Platform.isIOS;

  Future<T?> _call<T>(String method, [Map<String, Object?>? args]) async {
    if (!supported) return null;
    try {
      return await _channel.invokeMethod<T>(method, args);
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  @override
  Future<BlockingStatus> status() async {
    final m = await _call<Map<Object?, Object?>>('status');
    return (
      authorized: (m?['authorized'] as bool?) ?? false,
      selection: BlockingSelection.fromMap(m),
    );
  }

  @override
  Future<bool> requestAuthorization() async =>
      await _call<bool>('requestAuthorization') ?? false;

  @override
  Future<BlockingSelection?> pick({
    required String title,
    required String cancel,
    required String done,
  }) async {
    final m = await _call<Map<Object?, Object?>>('pickApps', {
      'title': title,
      'cancel': cancel,
      'done': done,
    });
    return m == null ? null : BlockingSelection.fromMap(m);
  }

  @override
  Future<BlockingSelection> commit({required bool keep}) async =>
      BlockingSelection.fromMap(
        await _call<Map<Object?, Object?>>('commitSelection', {'keep': keep}),
      );

  @override
  Future<void> setShieldLook(ShieldLook l) => _call<void>('setShieldLook', {
    'title': l.title,
    'subtitle': l.subtitle,
    'button': l.button,
    'background': l.background,
    'text': l.text,
    'accent': l.accent,
  });

  @override
  Future<bool> startShield(DateTime until) async =>
      await _call<bool>('startShield', {
        'endsAt': until.millisecondsSinceEpoch / 1000,
      }) ??
      false;

  @override
  Future<void> stopShield() => _call<void>('stopShield');
}

final appBlockingProvider = Provider<AppBlocking>((ref) => NativeAppBlocking());

/// Özellik görünür mü? Sunucudaki anahtar açıksa (Apple izni gelince).
/// Geliştirme ve profil derlemesinde (iPhone'da deneme) her zaman görünür.
final blockingAvailableProvider = Provider<bool>(
  (ref) =>
      ref.watch(appBlockingProvider).supported &&
      (!kReleaseMode || ref.watch(remoteConfigProvider).blockingEnabled),
);

/// Odakta kalkan açılsın mı? (Seçim ve izin yerel kodda ayrıca denetlenir.)
final blockingActiveProvider = Provider<bool>(
  (ref) =>
      ref.watch(blockingAvailableProvider) &&
      ref.watch(settingsProvider.select((s) => s.blockDuringFocus)),
);

/// Engelleme ekranı için izin ve seçim durumu.
final blockingStatusProvider = FutureProvider.autoDispose<BlockingStatus>(
  (ref) => ref.watch(appBlockingProvider).status(),
);

/// Pro bittiyse ve seçim ücretsiz sınırı aşıyorsa kalkan yine de açılır;
/// yeni seçim yapılırken sınır uygulanır.
bool selectionAllowed(BlockingSelection s, {required bool isPro}) =>
    isPro || s.fitsFree();
