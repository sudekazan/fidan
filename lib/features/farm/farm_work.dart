import '../../core/rules/farm_rules.dart';
import 'farm_model.dart';

/// Hayvan ve ağaçtan toplananlar.
enum Gathering {
  milk(cowProduce),
  eggs(henProduce),
  fruit(treeProduce);

  const Gathering(this.produce);
  final Produce produce;

  static Gathering? of(FarmThing thing) => switch (thing) {
    FarmThing.cowPen => milk,
    FarmThing.henPen => eggs,
    FarmThing.tree => fruit,
    _ => null,
  };
}

/// Büyüme, biçme, ekme ve toplama. Hepsi yeni durum döndürür; yapılacak bir
/// şey yoksa aynı durumu verir (çiftlik planı 2).
extension FarmWork on FarmState {
  /// Bütün ürünler odak süresi kadar ilerler.
  FarmState grow(Duration focused) {
    List<FarmAnimal> fed(List<FarmAnimal> animals, Produce produce) => [
      for (final a in animals)
        FarmAnimal(a.id, growSeconds(a.seconds, focused.inSeconds, produce)),
    ];
    return copyWith(
      items: [
        for (final i in items)
          if (i.produce case final p?)
            i.grown(growSeconds(i.seconds, focused.inSeconds, p))
          else
            i,
      ],
      cows: fed(cows, cowProduce),
      hens: fed(hens, henProduce),
    );
  }

  /// Toplanmayı bekleyen tarla, ağaç ve hayvanların kimlikleri.
  Set<String> get readyIds => {
    for (final i in items)
      if (i.ready) i.id,
    for (final a in cows)
      if (a.seconds >= cowProduce.seconds) a.id,
    for (final a in hens)
      if (a.seconds >= henProduce.seconds) a.id,
  };

  Iterable<FarmItem> get fields =>
      items.where((i) => i.thing == FarmThing.field);

  /// Hazır ekini biçer; tarla boşalır. [resow] ise aynı ekin yeniden ekilir.
  FarmState reap(String fieldId, {bool isPro = false, bool resow = false}) {
    final field = fields.where((f) => f.id == fieldId).firstOrNull;
    if (field == null || !field.ready) return this;
    return copyWith(
      items: _with(field.sown(resow ? field.crop : null)),
      coins: coins + harvestCoins(field.produce!, isPro: isPro),
    );
  }

  /// Boş tarlaya ekilir. Daha hiç büyümemiş ekin değiştirilebilir; büyümeye
  /// başlayan korunur ki odak süresi boşa gitmesin.
  bool canSow(FarmItem field, Crop crop) =>
      field.thing == FarmThing.field &&
      level >= crop.level &&
      field.seconds == 0 &&
      field.crop != crop;

  FarmState sow(String fieldId, Crop crop) {
    final field = fields.where((f) => f.id == fieldId).firstOrNull;
    if (field == null || !canSow(field, crop)) return this;
    return copyWith(items: _with(field.sown(crop)));
  }

  /// Hazır süt, yumurta ya da meyvenin tamamını toplar.
  FarmState gather(Gathering what, {bool isPro = false}) {
    final each = harvestCoins(what.produce, isPro: isPro);
    if (what == Gathering.fruit) {
      final trees = items.where((i) => i.thing == FarmThing.tree && i.ready);
      if (trees.isEmpty) return this;
      return copyWith(
        items: [
          for (final i in items)
            i.thing == FarmThing.tree && i.ready ? i.grown(0) : i,
        ],
        coins: coins + trees.length * each,
      );
    }
    final milk = what == Gathering.milk;
    final animals = milk ? cows : hens;
    bool done(FarmAnimal a) => a.seconds >= what.produce.seconds;
    final count = animals.where(done).length;
    if (count == 0) return this;
    final left = [for (final a in animals) done(a) ? FarmAnimal(a.id) : a];
    return copyWith(
      cows: milk ? left : null,
      hens: milk ? null : left,
      coins: coins + count * each,
    );
  }

  /// Her şeyi toplar ve biçilen tarlalara aynı ekini yeniden eker.
  FarmState gatherAll({bool isPro = false}) {
    var farm = this;
    for (final f in fields) {
      farm = farm.reap(f.id, isPro: isPro, resow: true);
    }
    for (final what in Gathering.values) {
      farm = farm.gather(what, isPro: isPro);
    }
    return farm;
  }

  /// Hazır olmaya en yakın hayvanın biriken süresi; hayvan yoksa null.
  int? nearest(Gathering what) {
    final animals = what == Gathering.milk ? cows : hens;
    if (animals.isEmpty) return null;
    return animals.map((a) => a.seconds).reduce((a, b) => a > b ? a : b);
  }

  List<FarmItem> _with(FarmItem item) => [
    for (final i in items) i.id == item.id ? item : i,
  ];
}
