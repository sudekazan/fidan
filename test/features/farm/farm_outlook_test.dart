import 'package:fidan/core/rules/farm_rules.dart';
import 'package:fidan/features/farm/farm_model.dart';
import 'package:fidan/features/farm/farm_outlook.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  FarmItem field(String id, Crop? crop, int minutes) => FarmItem(
    id: id,
    thing: FarmThing.field,
    cell: const (0, 0),
    crop: crop,
    seconds: minutes * 60,
  );

  final farm = FarmState(
    items: [
      field('a', Crop.wheat, 15),
      field('b', Crop.wheat, 0),
      field('c', Crop.sunflower, 5),
      field('d', null, 0),
    ],
    cows: const [FarmAnimal('cow_1', 0), FarmAnimal('cow_2', 10 * 60)],
    hens: const [FarmAnimal('hen_1', 15 * 60)],
  );

  test('seansla hazır olacaklar önce, sonra en az süresi kalan', () {
    final after = farm.outlookAfter(const Duration(minutes: 15));
    expect(
      [for (final o in after) (o.product, o.ready, o.minutesLeft)],
      [
        // Zaten hazır olan buğday ve yumurta sayılmaz; o tarla ve tavuk
        // bu sürede birer tane daha verir.
        (FarmProduct.wheat, 2, 15),
        (FarmProduct.eggs, 1, 15),
        (FarmProduct.sunflower, 0, 5),
        (FarmProduct.milk, 0, 5),
      ],
    );
    expect(farm.hasReady, isTrue);
    expect(farm.hasEmptyField, isTrue);
  });

  test('uzun seansta aynı hayvan birkaç kez ürün verir', () {
    final after = farm.outlookAfter(const Duration(hours: 2));
    int ready(FarmProduct p) => after.firstWhere((o) => o.product == p).ready;
    expect(ready(FarmProduct.eggs), 8);
    expect(ready(FarmProduct.milk), 8);
  });

  test('bekleyen ürün, yenisi yetişmeyecekse kalan süresiyle görünür', () {
    final after = farm.outlookAfter(const Duration(minutes: 5));
    final eggs = after.firstWhere((o) => o.product == FarmProduct.eggs);
    expect((eggs.ready, eggs.minutesLeft), (0, 10));
  });

  test('şimdiki hazır ürünler ve getirecekleri coin', () {
    final now = {for (final o in farm.outlook) o.product: o};
    expect(now[FarmProduct.wheat]!.ready, 1);
    expect(now[FarmProduct.wheat]!.coins(), 3);
    expect(now[FarmProduct.wheat]!.coins(isPro: true), 6);
    expect(now[FarmProduct.eggs]!.coins(), 1);
    expect(now[FarmProduct.milk]!.minutesLeft, 20);
  });
}
