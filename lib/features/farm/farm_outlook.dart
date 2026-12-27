import 'dart:math' as math;

import '../../core/rules/farm_rules.dart';
import 'art/farm_art.dart';
import 'farm_model.dart';
import 'farm_tool.dart';
import 'farm_work.dart';

/// Çiftlikten toplanan ürünler.
enum FarmProduct {
  wheat,
  sunflower,
  grape,
  eggs,
  milk,
  fruit;

  /// Tarlada yetişiyorsa ekini.
  Crop? get crop => switch (this) {
    wheat => Crop.wheat,
    sunflower => Crop.sunflower,
    grape => Crop.grape,
    _ => null,
  };

  Produce get produce => switch (this) {
    eggs => henProduce,
    milk => cowProduce,
    fruit => treeProduce,
    _ => crop!.produce,
  };

  FarmArt get icon => switch (this) {
    eggs => FarmArt.iconEgg,
    milk => FarmArt.iconMilk,
    fruit => FarmArt.iconFruit,
    _ => iconOfCrop(crop!),
  };
}

/// Listedeki bir satır; aynı ürünün hepsi tek satırdır.
class ProductOutlook {
  const ProductOutlook(
    this.product, {
    this.ready = 0,
    this.earned = 0,
    this.nearest,
  });
  final FarmProduct product;

  /// Kaç ürün hazır. Uzun bir seansta aynı inek birkaç süt verebilir.
  final int ready;

  /// Hazır ürünlerin coin'i, Pro'suz. Meyvede ağacın türüne göre değişir.
  final int earned;

  /// Sıradaki üründe en çok ilerleyenin biriken süresi (saniye).
  final int? nearest;

  /// Sıradaki ürünün hazır olması için gereken dakika.
  int get minutesLeft => switch (nearest) {
    final s? => ((product.produce.seconds - s) / 60).ceil(),
    null => 0,
  };

  int coins({bool isPro = false}) => proCoins(earned, isPro: isPro);
}

/// Seanstan önce, seans sırasında ve sonunda gösterilen ürün listeleri.
extension FarmOutlook on FarmState {
  Map<FarmProduct, List<int>> get _seconds => {
    for (final p in FarmProduct.values)
      p: switch (p) {
        FarmProduct.eggs => [for (final a in hens) a.seconds],
        FarmProduct.milk => [for (final a in cows) a.seconds],
        FarmProduct.fruit => [
          for (final i in placed)
            if (i.thing == FarmThing.tree) i.seconds,
        ],
        _ => [
          for (final f in fields)
            if (f.crop == p.crop) f.seconds,
        ],
      },
  };

  int _earned(FarmProduct p, List<int> all) => p == FarmProduct.fruit
      ? placed
            .where((i) => i.thing == FarmThing.tree)
            .fold(0, (n, i) => n + i.batches * i.produce!.coins)
      : all.fold(0, (n, s) => n + batchesOf(s, p.produce) * p.produce.coins);

  /// Çiftlikteki ürünlerin şimdiki hâli.
  List<ProductOutlook> get outlook => [
    for (final MapEntry(key: p, value: all) in _seconds.entries)
      if (all.isNotEmpty)
        ProductOutlook(
          p,
          ready: all.fold(0, (n, s) => n + batchesOf(s, p.produce)),
          earned: _earned(p, all),
          nearest: [for (final s in all) leftoverOf(s, p.produce)]
              .reduce(math.max),
        ),
  ];

  /// [focus] kadar odaklanınca ne olur? Yalnızca bu sürede hazır olanlar
  /// sayılır; zaten toplanmayı bekleyenler sayıya girmez. Önce hazır
  /// olacaklar, sonra en az süresi kalanlar gelir.
  List<ProductOutlook> outlookAfter(Duration focus) {
    final waiting = {for (final o in outlook) o.product: o};
    return [
      for (final o in grow(focus).outlook)
        ProductOutlook(
          o.product,
          ready: o.ready - waiting[o.product]!.ready,
          earned: o.earned - waiting[o.product]!.earned,
          nearest: o.nearest,
        ),
    ]..sort((a, b) {
      int rank(ProductOutlook o) => o.ready > 0 ? 0 : o.minutesLeft;
      final byTime = rank(a).compareTo(rank(b));
      return byTime != 0 ? byTime : a.product.index - b.product.index;
    });
  }

  bool get hasReady => readyIds.isNotEmpty;
  bool get hasEmptyField => fields.any((f) => f.crop == null);
}
