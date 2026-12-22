import 'package:fidan/core/settings/settings.dart';
import 'package:fidan/features/pro/pro_controller.dart';
import 'package:fidan/features/pro/purchases.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_purchases.dart';

void main() {
  late FakePurchases store;
  late SharedPreferences prefs;

  ProviderContainer make() {
    final c = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        purchaseGatewayProvider.overrideWithValue(store),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    store = FakePurchases();
  });

  test('satın alma Pro açar ve durum cihazda kalır', () async {
    final c = make();
    expect(c.read(isProProvider), isFalse);
    final out = await c.read(proProvider.notifier).buy(FakePurchases.annual);
    expect(out, PurchaseOutcome.success);
    expect(c.read(isProProvider), isTrue);

    // İnternetsiz yeni açılış: son bilinen durum geçerli.
    final again = make();
    expect(again.read(proProvider).kind, PlanKind.annual);
  });

  test('vazgeçilen satın alma durumu değiştirmez', () async {
    store.nextOutcome = PurchaseOutcome.canceled;
    final c = make();
    final out = await c.read(proProvider.notifier).buy(FakePurchases.monthly);
    expect(out, PurchaseOutcome.canceled);
    expect(c.read(isProProvider), isFalse);
  });

  test('geri yükleme: bulunursa true, yoksa false, hata null', () async {
    final c = make();
    final n = c.read(proProvider.notifier);
    expect(await n.restore(), isNull);
    store.restored = ProStatus.free;
    expect(await n.restore(), isFalse);
    store.restored = const ProStatus(active: true, kind: PlanKind.lifetime);
    expect(await n.restore(), isTrue);
    expect(c.read(proProvider).kind, PlanKind.lifetime);
  });

  test('mağazadan gelen değişiklik (süre bitti) Pro kapatır', () async {
    final c = make();
    await c.read(proProvider.notifier).buy(FakePurchases.monthly);
    store.changesController.add(ProStatus.free);
    await Future<void>.delayed(Duration.zero);
    expect(c.read(isProProvider), isFalse);
  });
}
