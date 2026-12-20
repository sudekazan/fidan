import 'package:material_ui/material_ui.dart' show immutable;

/// Orman ve istatistik ekranlarındaki dönem.
enum PeriodKind { day, week, month, year }

@immutable
class Period {
  const Period._(this.kind, this.start);

  /// [now] içeren dönem. [firstWeekday]: 1 = pazartesi … 7 = pazar
  /// (cihazın bölge ayarından gelir).
  factory Period.containing(
    PeriodKind kind,
    DateTime now, {
    int firstWeekday = 1,
  }) {
    final d = DateTime(now.year, now.month, now.day);
    return switch (kind) {
      PeriodKind.day => Period._(kind, d),
      PeriodKind.week => Period._(
        kind,
        DateTime(d.year, d.month, d.day - ((d.weekday - firstWeekday) % 7)),
      ),
      PeriodKind.month => Period._(kind, DateTime(d.year, d.month)),
      PeriodKind.year => Period._(kind, DateTime(d.year)),
    };
  }

  final PeriodKind kind;
  final DateTime start;

  DateTime get end => shift(1).start;

  Period shift(int n) => switch (kind) {
    PeriodKind.day => Period._(
      kind,
      DateTime(start.year, start.month, start.day + n),
    ),
    PeriodKind.week => Period._(
      kind,
      DateTime(start.year, start.month, start.day + 7 * n),
    ),
    PeriodKind.month => Period._(kind, DateTime(start.year, start.month + n)),
    PeriodKind.year => Period._(kind, DateTime(start.year + n)),
  };

  Period get previous => shift(-1);
  Period get next => shift(1);

  bool contains(DateTime t) => !t.isBefore(start) && t.isBefore(end);

  /// Orman arazisinin başlangıç boyutu (EK C).
  int get baseGrid => switch (kind) {
    PeriodKind.day => 4,
    PeriodKind.week => 6,
    PeriodKind.month || PeriodKind.year => 10,
  };

  @override
  bool operator ==(Object other) =>
      other is Period && other.kind == kind && other.start == start;

  @override
  int get hashCode => Object.hash(kind, start);
}

/// Izgaradaki bir karo.
typedef Tile = ({int i, int j});

/// Ormanın yerleşimi: ızgara boyutu, ağaçların karoları, gölet ve çiçekler.
class ForestLayout {
  ForestLayout._({
    required this.n,
    required this.treeTiles,
    required this.pondTiles,
    required this.flowerTiles,
    required this.grassTiles,
  });

  /// EK C: önce (i + j) çift karolar, (i + j) küçükten büyüğe (arkadan öne);
  /// sonra tekler. Gölet varsa ortadaki 2×2 atlanır. Arazi dolunca ızgara
  /// bir halka büyür; hiçbir ağaç kaybolmaz.
  factory ForestLayout.compute({
    required int trees,
    required int liveTrees,
    required int baseGrid,
  }) {
    final pond = liveTrees >= 30;
    var n = baseGrid;
    while (true) {
      final pondTiles = pond ? _pondTiles(n) : const <Tile>[];
      final order = tileOrder(n).where((t) => !pondTiles.contains(t)).toList();
      if (order.length >= trees) {
        final treeTiles = order.take(trees).toList();
        final empty = order.skip(trees).toList();
        // Her 2 canlı ağaçta 1 çiçek (5 canlı ağaçtan itibaren); önce tek karolar.
        final flowerCount = liveTrees >= 5 ? liveTrees ~/ 2 : 0;
        final odd = empty.where((t) => (t.i + t.j).isOdd).toList();
        final even = empty.where((t) => (t.i + t.j).isEven).toList();
        final flowerTiles = [...odd, ...even].take(flowerCount).toList();
        final rest = empty.where((t) => !flowerTiles.contains(t)).toList();
        final grassTiles = [
          for (var k = 0; k < rest.length; k++)
            if (k % 3 == 0) rest[k],
        ];
        return ForestLayout._(
          n: n,
          treeTiles: treeTiles,
          pondTiles: pondTiles,
          flowerTiles: flowerTiles,
          grassTiles: grassTiles,
        );
      }
      n++;
    }
  }

  final int n;
  final List<Tile> treeTiles;
  final List<Tile> pondTiles;
  final List<Tile> flowerTiles;
  final List<Tile> grassTiles;

  static List<Tile> tileOrder(int n) {
    final all = [
      for (var i = 0; i < n; i++)
        for (var j = 0; j < n; j++) (i: i, j: j),
    ];
    int cmp(Tile a, Tile b) {
      final s = (a.i + a.j).compareTo(b.i + b.j);
      return s != 0 ? s : a.i.compareTo(b.i);
    }

    final even = all.where((t) => (t.i + t.j).isEven).toList()..sort(cmp);
    final odd = all.where((t) => (t.i + t.j).isOdd).toList()..sort(cmp);
    return [...even, ...odd];
  }

  static List<Tile> _pondTiles(int n) {
    final a = (n - 2) ~/ 2;
    return [
      (i: a, j: a),
      (i: a + 1, j: a),
      (i: a, j: a + 1),
      (i: a + 1, j: a + 1),
    ];
  }
}

/// Ormandaki canlılar (seçili dönemin canlı ağaç sayısına göre).
enum Creature {
  flowers,
  orangeButterfly,
  bee,
  blueButterfly,
  pond,
  secondBee,
  birds,
}

/// EK C canlanma eşikleri.
Set<Creature> creaturesFor(int liveTrees) => {
  if (liveTrees >= 5) Creature.flowers,
  if (liveTrees >= 10) Creature.orangeButterfly,
  if (liveTrees >= 15) Creature.bee,
  if (liveTrees >= 20) Creature.blueButterfly,
  if (liveTrees >= 30) Creature.pond,
  if (liveTrees >= 30) Creature.secondBee,
  if (liveTrees >= 50) Creature.birds,
};

/// Gece saatleri (20:00–06:00): zemin koyulaşır, kelebek ve arıların yerine
/// ateşböcekleri gelir.
bool isNight(DateTime t) => t.hour >= 20 || t.hour < 6;
