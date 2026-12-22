import 'dart:async';

import 'package:fidan/features/pro/purchases.dart';

/// Mağaza yerine: planlar ve sonuçlar testte belirlenir.
class FakePurchases implements PurchaseGateway {
  final changesController = StreamController<ProStatus>.broadcast();
  ProStatus current = ProStatus.free;
  PurchaseOutcome nextOutcome = PurchaseOutcome.success;
  ProStatus? restored;
  String? loggedIn;

  static const annual = ProPlan(
    kind: PlanKind.annual,
    price: r'$24.00',
    priceValue: 24,
    currencyCode: 'USD',
    trialDays: 7,
  );
  static const monthly = ProPlan(
    kind: PlanKind.monthly,
    price: r'$4.00',
    priceValue: 4,
    currencyCode: 'USD',
  );
  static const lifetime = ProPlan(
    kind: PlanKind.lifetime,
    price: r'$40.00',
    priceValue: 40,
    currencyCode: 'USD',
  );

  @override
  bool get available => true;
  @override
  Future<void> configure() async {}
  @override
  Future<ProStatus> status() async => current;
  @override
  Stream<ProStatus> get changes => changesController.stream;
  @override
  Future<List<ProPlan>> plans() async => const [annual, monthly, lifetime];

  @override
  Future<(PurchaseOutcome, ProStatus?)> buy(ProPlan plan) async {
    if (nextOutcome != PurchaseOutcome.success) return (nextOutcome, null);
    current = ProStatus(
      active: true,
      kind: plan.kind,
      expiresAt: plan.kind == PlanKind.lifetime ? null : DateTime(2027, 1, 1),
      willRenew: plan.kind != PlanKind.lifetime,
    );
    return (PurchaseOutcome.success, current);
  }

  @override
  Future<ProStatus?> restore() async => restored;
  @override
  Future<void> logIn(String userId) async => loggedIn = userId;
  @override
  Future<void> logOut() async => loggedIn = null;
}
