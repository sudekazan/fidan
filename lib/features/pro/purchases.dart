import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

/// RevenueCat'in herkese açık iOS SDK anahtarı (gizli değildir), derlemede
/// verilir: `--dart-define=REVENUECAT_IOS_KEY=appl_...`.
/// Boşsa satın alma kullanılamaz; uygulama ücretsiz sürüm gibi çalışır.
const revenueCatKey = String.fromEnvironment('REVENUECAT_IOS_KEY');

/// RevenueCat'teki Pro yetkisinin kimliği (Sude: "pro").
const proEntitlement = 'pro';

enum PlanKind { annual, monthly, lifetime }

/// Pro ekranındaki bir seçenek. Fiyatlar mağazadan gelir, koda yazılmaz.
@immutable
class ProPlan {
  const ProPlan({
    required this.kind,
    required this.price,
    required this.priceValue,
    required this.currencyCode,
    this.trialDays,
    this.handle,
  });

  final PlanKind kind;

  /// Yerel biçimli fiyat, örn. "$19.99" ya da "₺399,99".
  final String price;
  final double priceValue;
  final String currencyCode;

  /// Ücretsiz deneme günü (yalnızca deneme varsa).
  final int? trialDays;

  /// Satın almada kullanılan mağaza nesnesi.
  final Object? handle;
}

/// Pro durumu; internet yokken son bilinen durum geçerlidir.
@immutable
class ProStatus {
  const ProStatus({
    this.active = false,
    this.kind,
    this.expiresAt,
    this.willRenew = false,
  });

  static const free = ProStatus();

  final bool active;
  final PlanKind? kind;

  /// Abonelikte yenileme ya da bitiş tarihi; ömür boyuda boş.
  final DateTime? expiresAt;
  final bool willRenew;

  Map<String, Object?> toJson() => {
    'active': active,
    'kind': kind?.name,
    'expiresAt': expiresAt?.toIso8601String(),
    'willRenew': willRenew,
  };

  factory ProStatus.fromJson(Map<String, Object?> j) => ProStatus(
    active: j['active'] as bool? ?? false,
    kind: PlanKind.values.where((k) => k.name == j['kind']).firstOrNull,
    expiresAt: j['expiresAt'] == null
        ? null
        : DateTime.tryParse(j['expiresAt'] as String),
    willRenew: j['willRenew'] as bool? ?? false,
  );

  @override
  bool operator ==(Object other) =>
      other is ProStatus &&
      other.active == active &&
      other.kind == kind &&
      other.expiresAt == expiresAt &&
      other.willRenew == willRenew;

  @override
  int get hashCode => Object.hash(active, kind, expiresAt, willRenew);
}

enum PurchaseOutcome { success, canceled, failed }

/// Mağaza bağlantısı; testlerde sahtesi kullanılır.
abstract class PurchaseGateway {
  bool get available;
  Future<void> configure();

  /// Mevcut Pro durumu (mağazaya sorar).
  Future<ProStatus> status();
  Stream<ProStatus> get changes;
  Future<List<ProPlan>> plans();
  Future<(PurchaseOutcome, ProStatus?)> buy(ProPlan plan);

  /// Geri yükleme sonrası durum; hata olursa null.
  Future<ProStatus?> restore();

  /// Sunucudaki kullanıcıyla eşle (webhook aynı kimliği görür).
  Future<void> logIn(String userId);
  Future<void> logOut();
}

class RevenueCatGateway implements PurchaseGateway {
  final _changes = StreamController<ProStatus>.broadcast();
  bool _configured = false;

  @override
  bool get available => revenueCatKey.isNotEmpty;

  @override
  Stream<ProStatus> get changes => _changes.stream;

  @override
  Future<void> configure() async {
    if (!available || _configured) return;
    await Purchases.configure(PurchasesConfiguration(revenueCatKey));
    Purchases.addCustomerInfoUpdateListener(
      (info) => _changes.add(_statusOf(info)),
    );
    _configured = true;
  }

  ProStatus _statusOf(CustomerInfo info) {
    final e = info.entitlements.active[proEntitlement];
    if (e == null) return ProStatus.free;
    final expires = e.expirationDate == null
        ? null
        : DateTime.tryParse(e.expirationDate!);
    final id = e.productIdentifier.toLowerCase();
    final kind = expires == null
        ? PlanKind.lifetime
        : id.contains('month')
        ? PlanKind.monthly
        : PlanKind.annual;
    return ProStatus(
      active: true,
      kind: kind,
      expiresAt: expires?.toLocal(),
      willRenew: e.willRenew,
    );
  }

  @override
  Future<ProStatus> status() async {
    if (!_configured) return ProStatus.free;
    return _statusOf(await Purchases.getCustomerInfo());
  }

  @override
  Future<List<ProPlan>> plans() async {
    if (!_configured) return const [];
    final offering = (await Purchases.getOfferings()).current;
    if (offering == null) return const [];
    ProPlan? plan(PlanKind kind, Package? p) {
      if (p == null) return null;
      final product = p.storeProduct;
      final intro = product.introductoryPrice;
      int? trial;
      if (intro != null && intro.price == 0) {
        final n = intro.periodNumberOfUnits * intro.cycles;
        trial = switch (intro.periodUnit) {
          PeriodUnit.day => n,
          PeriodUnit.week => n * 7,
          PeriodUnit.month => n * 30,
          PeriodUnit.year => n * 365,
          PeriodUnit.unknown => null,
        };
      }
      return ProPlan(
        kind: kind,
        price: product.priceString,
        priceValue: product.price,
        currencyCode: product.currencyCode,
        trialDays: trial,
        handle: p,
      );
    }

    return [
      ?plan(PlanKind.annual, offering.annual),
      ?plan(PlanKind.monthly, offering.monthly),
      ?plan(PlanKind.lifetime, offering.lifetime),
    ];
  }

  @override
  Future<(PurchaseOutcome, ProStatus?)> buy(ProPlan plan) async {
    try {
      final r = await Purchases.purchase(
        PurchaseParams.package(plan.handle! as Package),
      );
      final s = _statusOf(r.customerInfo);
      return (s.active ? PurchaseOutcome.success : PurchaseOutcome.failed, s);
    } on PlatformException catch (e) {
      final code = PurchasesErrorHelper.getErrorCode(e);
      if (code == PurchasesErrorCode.purchaseCancelledError) {
        return (PurchaseOutcome.canceled, null);
      }
      return (PurchaseOutcome.failed, null);
    }
  }

  @override
  Future<ProStatus?> restore() async {
    if (!_configured) return null;
    try {
      return _statusOf(await Purchases.restorePurchases());
    } on PlatformException {
      return null;
    }
  }

  @override
  Future<void> logIn(String userId) async {
    if (_configured) await Purchases.logIn(userId);
  }

  @override
  Future<void> logOut() async {
    if (!_configured) return;
    if (await Purchases.isAnonymous) return;
    await Purchases.logOut();
  }
}
