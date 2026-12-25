/// Çiftlik kuralları: nesnelerin kapladığı yer, süs ve bölge fiyatları.
/// Saf veri; çizime ve veritabanına dokunmaz (çiftlik planı 4).
library;

/// Haritaya konabilen her şey. [width] ve [height] kapladığı kare sayısı.
enum FarmThing {
  field(2, 2),
  cowPen(5, 5),
  henPen(4, 4),
  barn(4, 3),
  house(3, 3),
  board(1, 1),
  bale(1, 1),
  tree(1, 1, storable: true),
  path(1, 1, price: 5, storable: true),
  fence(1, 1, price: 5, storable: true, flips: true),
  flowerBed(1, 1, price: 10, storable: true),
  bench(1, 1, price: 25, storable: true, flips: true),
  lantern(1, 1, price: 30, storable: true),
  scarecrow(1, 1, price: 40, storable: true),
  well(1, 1, price: 80, storable: true),
  fountain(2, 2, price: 200, storable: true),
  windmill(2, 2, price: 300, storable: true);

  const FarmThing(
    this.width,
    this.height, {
    this.price,
    this.storable = false,
    this.flips = false,
  });

  final int width;
  final int height;

  /// Yalnızca süslerde dolu: süs dükkânındaki fiyatı.
  final int? price;

  /// Depoya kaldırılabilir mi? Tarla ve binalar yalnızca taşınır.
  final bool storable;

  /// Yönü değiştirilebilir mi?
  final bool flips;

  bool get isDecor => price != null;

  static final decor = [
    for (final t in values)
      if (t.isDecor) t,
  ];
}

/// Seviye ve coin ile açılan bölgeler; [home] baştan açıktır.
enum FarmRegion {
  home(1, 0),
  leftMeadow(5, 150),
  rightMeadow(8, 350),
  forestEdge(10, 600),
  deepForest(12, 1000),
  farBank(14, 1500);

  const FarmRegion(this.level, this.price);
  final int level;
  final int price;
}
