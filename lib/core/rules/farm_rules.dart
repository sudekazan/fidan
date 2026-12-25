/// Çiftlik kuralları: nesnelerin kapladığı yer, süs ve parsel fiyatları.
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

/// Haritanın bölümleri; her biri birkaç parselden oluşur.
enum FarmZone { home, leftMeadow, rightMeadow, forestEdge, deepForest, farBank }

/// Tek tek satın alınan arazi parçaları; [home] baştan kullanıcınındır.
/// Yalnızca kendi arazisine bitişik parsel alınır; karşı kıyı için
/// üstteki ormanın tamamı gerekir.
enum FarmParcel {
  home(FarmZone.home, 1, 0),
  left1(FarmZone.leftMeadow, 5, 40),
  left2(FarmZone.leftMeadow, 5, 60),
  left3(FarmZone.leftMeadow, 6, 80),
  right1(FarmZone.rightMeadow, 8, 120),
  right2(FarmZone.rightMeadow, 8, 150),
  edge1(FarmZone.forestEdge, 9, 110),
  edge2(FarmZone.forestEdge, 10, 160),
  edge3(FarmZone.forestEdge, 10, 180),
  edge4(FarmZone.forestEdge, 11, 200),
  deep1(FarmZone.deepForest, 11, 140),
  deep2(FarmZone.deepForest, 12, 170),
  deep3(FarmZone.deepForest, 12, 210),
  deep4(FarmZone.deepForest, 13, 230),
  deep5(FarmZone.deepForest, 13, 280),
  far1(FarmZone.farBank, 14, 540),
  far2(FarmZone.farBank, 14, 460),
  far3(FarmZone.farBank, 14, 400);

  const FarmParcel(this.zone, this.level, this.price);
  final FarmZone zone;
  final int level;
  final int price;

  bool get isForest =>
      zone == FarmZone.forestEdge || zone == FarmZone.deepForest;
}
