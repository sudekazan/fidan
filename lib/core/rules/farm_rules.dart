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
enum FarmZone { home, leftMeadow, rightMeadow, upperMeadow, topMeadow, farBank }

/// İlk parselin alınabildiği seviye. Sonrasını komşuluk ve coin belirler.
const parcelLevel = 5;

/// Tek tek satın alınan arazi parçaları; [home] baştan kullanıcınındır.
/// Bir parsel alınınca ona bitişik olanlar da satışa açılır. Karşı kıyı için
/// yukarıdaki parsellerin tamamı gerekir. Eve yakın olan daha ucuzdur.
enum FarmParcel {
  home(FarmZone.home, 0),
  left1(FarmZone.leftMeadow, 40),
  left2(FarmZone.leftMeadow, 110),
  left3(FarmZone.leftMeadow, 150),
  left4(FarmZone.leftMeadow, 220),
  left5(FarmZone.leftMeadow, 190),
  left6(FarmZone.leftMeadow, 135),
  right1(FarmZone.rightMeadow, 60),
  right2(FarmZone.rightMeadow, 100),
  right3(FarmZone.rightMeadow, 140),
  right4(FarmZone.rightMeadow, 160),
  right5(FarmZone.rightMeadow, 80),
  right6(FarmZone.rightMeadow, 130),
  right7(FarmZone.rightMeadow, 210),
  right8(FarmZone.rightMeadow, 250),
  right9(FarmZone.rightMeadow, 230),
  upper1(FarmZone.upperMeadow, 120),
  upper2(FarmZone.upperMeadow, 70),
  upper3(FarmZone.upperMeadow, 90),
  upper4(FarmZone.upperMeadow, 180),
  top1(FarmZone.topMeadow, 240),
  top2(FarmZone.topMeadow, 200),
  top3(FarmZone.topMeadow, 290),
  top4(FarmZone.topMeadow, 300),
  top5(FarmZone.topMeadow, 170),
  top6(FarmZone.topMeadow, 270),
  top7(FarmZone.topMeadow, 280),
  far1(FarmZone.farBank, 420),
  far2(FarmZone.farBank, 400),
  far3(FarmZone.farBank, 350),
  far4(FarmZone.farBank, 450),
  far5(FarmZone.farBank, 500);

  const FarmParcel(this.zone, this.price);
  final FarmZone zone;
  final int price;

  bool get isUpper =>
      zone == FarmZone.upperMeadow || zone == FarmZone.topMeadow;
}

// ---------------------------------------------------------------- Üretim

/// Bir ürünün gereken odak süresi ve getirdiği coin (çiftlik planı 3).
class Produce {
  const Produce(this.minutes, this.coins);
  final int minutes;
  final int coins;

  int get seconds => minutes * 60;
}

/// Tarlaya ekilenler. Tohum ücretsizdir; [level] açıldığı seviye.
enum Crop {
  wheat(1, Produce(15, 3)),
  sunflower(2, Produce(25, 5)),
  grape(5, Produce(60, 14));

  const Crop(this.level, this.produce);
  final int level;
  final Produce produce;
}

/// Yeni kullanıcının coin'i.
const startingCoins = 5;

const henProduce = Produce(15, 1);
const cowProduce = Produce(30, 3);

/// Çamın ve Pro ağaçlarının meyvesi. Her ağaç aynı sürede verir; coin'i
/// [treeProduceOf] belirler.
const treeProduce = Produce(60, 4);

/// Pahalı ağaç daha çok kazandırır; burada olmayan tür [treeProduce] verir.
const _treeCoins = {
  'cinar': 5,
  'ihlamur': 6,
  'sedir': 7,
  'mese': 8,
  'kiraz': 9,
  'erguvan': 10,
};

Produce treeProduceOf(String? species) =>
    Produce(treeProduce.minutes, _treeCoins[species] ?? treeProduce.coins);

/// Odak süresi kadar ilerler. Üst sınır yoktur: ürün hazır olunca artan
/// dakikalar sıradakine yazılır, hiçbir dakika boşa gitmez.
int growSeconds(int progress, int focusedSeconds) =>
    progress + (focusedSeconds < 0 ? 0 : focusedSeconds);

/// Biriken süreden kaç ürün çıktı?
int batchesOf(int seconds, Produce produce) => seconds ~/ produce.seconds;

/// Toplandıktan sonra sıradaki ürüne kalan süre.
int leftoverOf(int seconds, Produce produce) => seconds % produce.seconds;

/// Toplanan ürünün coin'i; Pro'da 2 kat.
int harvestCoins(Produce produce, {bool isPro = false}) =>
    proCoins(produce.coins, isPro: isPro);

int proCoins(int coins, {bool isPro = false}) => isPro ? coins * 2 : coins;

// ---------------------------------------------------------------- Dükkân

enum OfferKind { field, coop, hen, barn, cow, tree }

/// Dükkândaki bir satır. [number]: kaçıncı tarla, tavuk ya da inek; kümes ve
/// ahırda kat. Kümes ve ahırın 1. katı bir hayvanla gelir.
class FarmOffer {
  const FarmOffer(this.kind, this.number, this.level, this.price)
    : species = null,
      pro = false;
  const FarmOffer.tree(
    String this.species,
    this.level,
    this.price, {
    this.pro = false,
  }) : kind = OfferKind.tree,
       number = 1;

  final OfferKind kind;
  final int number;
  final int level;
  final int price;
  final String? species;

  /// Coin'le değil Pro'yla gelen ağaç.
  final bool pro;
}

/// İlk seansın sonunda hediye gelen ağaç; dükkânda da ücretsizdir.
const giftTree = 'cam';

/// Meyve bahçesinin açıldığı seviye.
const orchardLevel = 2;

const farmOffers = [
  // İlk seansın sonunda 9 coin olur; kümes hemen alınabilsin.
  FarmOffer(OfferKind.coop, 1, 1, 8),
  FarmOffer(OfferKind.hen, 2, 2, 10),
  FarmOffer(OfferKind.hen, 3, 2, 20),
  FarmOffer.tree(giftTree, orchardLevel, 0),
  FarmOffer.tree('zeytin', orchardLevel, 30),
  FarmOffer.tree('akcaagac', orchardLevel, 0, pro: true),
  FarmOffer.tree('manolya', orchardLevel, 0, pro: true),
  FarmOffer.tree('karlicam', orchardLevel, 0, pro: true),
  FarmOffer.tree('morsalkim', orchardLevel, 0, pro: true),
  FarmOffer(OfferKind.field, 2, 3, 30),
  FarmOffer.tree('cinar', 3, 60),
  FarmOffer(OfferKind.barn, 1, 4, 80),
  FarmOffer(OfferKind.cow, 2, 4, 90),
  FarmOffer(OfferKind.field, 3, 5, 120),
  FarmOffer.tree('ihlamur', 5, 100),
  FarmOffer(OfferKind.cow, 3, 6, 150),
  FarmOffer.tree('sedir', 6, 150),
  FarmOffer(OfferKind.coop, 2, 7, 180),
  FarmOffer(OfferKind.hen, 4, 7, 50),
  FarmOffer(OfferKind.hen, 5, 7, 70),
  FarmOffer(OfferKind.field, 4, 8, 300),
  FarmOffer.tree('mese', 8, 220),
  FarmOffer(OfferKind.barn, 2, 9, 400),
  FarmOffer(OfferKind.cow, 4, 9, 250),
  FarmOffer(OfferKind.cow, 5, 9, 350),
  FarmOffer.tree('kiraz', 9, 300),
  FarmOffer(OfferKind.field, 5, 10, 600),
  FarmOffer.tree('erguvan', 10, 400),
  FarmOffer(OfferKind.coop, 3, 11, 500),
  FarmOffer(OfferKind.hen, 6, 11, 120),
  FarmOffer(OfferKind.hen, 7, 11, 150),
  FarmOffer(OfferKind.hen, 8, 11, 180),
  FarmOffer(OfferKind.field, 6, 12, 900),
  FarmOffer(OfferKind.barn, 3, 13, 900),
  FarmOffer(OfferKind.cow, 6, 13, 500),
  FarmOffer(OfferKind.cow, 7, 13, 600),
  FarmOffer(OfferKind.cow, 8, 13, 700),
];

/// Kümes ya da ahırın [tier]. katında kaç hayvan durur?
int animalCapacity(int tier) => switch (tier) {
  <= 0 => 0,
  1 => 3,
  2 => 5,
  _ => 8,
};

/// Kullanıcının üreticileri.
class FarmOwned {
  const FarmOwned({
    this.fields = 1,
    this.coopTier = 0,
    this.hens = 0,
    this.barnTier = 0,
    this.cows = 0,
    this.trees = const {},
  });

  final int fields;
  final int coopTier;
  final int hens;
  final int barnTier;
  final int cows;
  final Set<String> trees;

  int countOf(OfferKind kind) => switch (kind) {
    OfferKind.field => fields,
    OfferKind.coop => coopTier,
    OfferKind.hen => hens,
    OfferKind.barn => barnTier,
    OfferKind.cow => cows,
    OfferKind.tree => trees.length,
  };

  bool has(FarmOffer o) => o.species == null
      ? countOf(o.kind) >= o.number
      : trees.contains(o.species);
}

/// [from] seviyesinden sonra, [to] dahil açılan dükkân satırları.
Iterable<FarmOffer> offersUnlocked(int from, int to) =>
    farmOffers.where((o) => o.level > from && o.level <= to);

/// Dükkândaki satır neden alınamıyor?
enum OfferLock {
  owned,
  level,

  /// Önce sıradaki alınmalı ya da bina büyütülmeli.
  previous,
  pro,
  coins,
}

/// [price] verilirse satırın fiyatı yerine o geçerlidir.
OfferLock? offerLock(
  FarmOffer o,
  FarmOwned owned, {
  required int level,
  required int coins,
  int? price,
  bool isPro = false,
}) {
  if (owned.has(o)) return OfferLock.owned;
  if (level < o.level) return OfferLock.level;
  if (o.pro && !isPro) return OfferLock.pro;
  final room = switch (o.kind) {
    OfferKind.hen => animalCapacity(owned.coopTier) >= o.number,
    OfferKind.cow => animalCapacity(owned.barnTier) >= o.number,
    _ => true,
  };
  if (!room || o.species == null && owned.countOf(o.kind) != o.number - 1) {
    return OfferLock.previous;
  }
  return coins < (price ?? o.price) ? OfferLock.coins : null;
}
