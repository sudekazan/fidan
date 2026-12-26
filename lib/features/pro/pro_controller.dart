import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/settings/settings.dart';
import 'purchases.dart';

const _statusKey = 'pro.status';

final purchaseGatewayProvider = Provider<PurchaseGateway>(
  (ref) => RevenueCatGateway(),
);

/// Pro durumu. Mağazadan gelen her değişiklik cihazda saklanır; internet
/// yokken son bilinen durum geçerli sayılır (belge: Abonelik).
class ProController extends Notifier<ProStatus> {
  PurchaseGateway get _gateway => ref.read(purchaseGatewayProvider);

  @override
  ProStatus build() {
    final sub = _gateway.changes.listen(_save);
    ref.onDispose(sub.cancel);
    final raw = ref.read(sharedPreferencesProvider).getString(_statusKey);
    if (raw == null) return ProStatus.free;
    try {
      return ProStatus.fromJson(
        (jsonDecode(raw) as Map).cast<String, Object?>(),
      );
    } catch (_) {
      return ProStatus.free;
    }
  }

  /// Açılışta: mağazaya bağlan, güncel durumu al.
  Future<void> refresh() async {
    try {
      await _gateway.configure();
      await _save(await _gateway.status());
    } catch (_) {
      // İnternet yok: son bilinen durum kalır.
    }
  }

  Future<void> _save(ProStatus s) async {
    if (s == state) return;
    state = s;
    await ref
        .read(sharedPreferencesProvider)
        .setString(_statusKey, jsonEncode(s.toJson()));
  }

  Future<PurchaseOutcome> buy(ProPlan plan) async {
    final (outcome, status) = await _gateway.buy(plan);
    if (status != null) await _save(status);
    return outcome;
  }

  /// Geri yükleme: Pro bulunduysa true, bulunamadıysa false, hata olursa null.
  Future<bool?> restore() async {
    final s = await _gateway.restore();
    if (s == null) return null;
    await _save(s);
    return s.active;
  }
}

final proProvider = NotifierProvider<ProController, ProStatus>(
  ProController.new,
);

final isProProvider = Provider<bool>((ref) => ref.watch(proProvider).active);

/// Mağaza bağlantısı var mı? (Yoksa Pro ekranı satın alma göstermez.)
final purchasesAvailableProvider = Provider<bool>(
  (ref) => ref.watch(purchaseGatewayProvider).available,
);

/// Pro'ya götüren kapılar görünsün mü? Satın alınamayan Pro önerilmez; zaten
/// Pro olan ise her şeyini görür.
final proVisibleProvider = Provider<bool>(
  (ref) => ref.watch(isProProvider) || ref.watch(purchasesAvailableProvider),
);
