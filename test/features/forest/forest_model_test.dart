import 'package:fidan/features/forest/forest_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Dönem', () {
    final now = DateTime(2026, 12, 17, 15); // perşembe

    test('hafta pazartesi ya da pazar başlar (bölgeye göre)', () {
      expect(
        Period.containing(PeriodKind.week, now).start,
        DateTime(2026, 12, 14),
      );
      expect(
        Period.containing(PeriodKind.week, now, firstWeekday: 7).start,
        DateTime(2026, 12, 13),
      );
    });

    test('önceki/sonraki ve sınırlar', () {
      final m = Period.containing(PeriodKind.month, now);
      expect(m.start, DateTime(2026, 12));
      expect(m.end, DateTime(2027, 1));
      expect(m.next.start, DateTime(2027, 1));
      expect(m.previous.start, DateTime(2026, 11));
      expect(m.contains(DateTime(2026, 12, 31, 23, 59)), isTrue);
      expect(m.contains(DateTime(2027, 1, 1)), isFalse);
      expect(
        Period.containing(PeriodKind.day, now).next.start,
        DateTime(2026, 12, 18),
      );
      expect(Period.containing(PeriodKind.year, now).start, DateTime(2026));
    });

    test('arazi boyutları: gün 4, hafta 6, ay 10', () {
      expect(Period.containing(PeriodKind.day, now).baseGrid, 4);
      expect(Period.containing(PeriodKind.week, now).baseGrid, 6);
      expect(Period.containing(PeriodKind.month, now).baseGrid, 10);
    });
  });

  group('Yerleşim', () {
    test('önce dama deseni (çift karolar), arkadan öne', () {
      final order = ForestLayout.tileOrder(4);
      expect(order.take(8).every((t) => (t.i + t.j).isEven), isTrue);
      expect(order.first, (i: 0, j: 0));
      expect(order.skip(8).every((t) => (t.i + t.j).isOdd), isTrue);
      final sums = order.take(8).map((t) => t.i + t.j).toList();
      expect(sums, [...sums]..sort());
    });

    test('her açılışta aynı yerleşim', () {
      final a = ForestLayout.compute(trees: 7, liveTrees: 6, baseGrid: 4);
      final b = ForestLayout.compute(trees: 7, liveTrees: 6, baseGrid: 4);
      expect(a.treeTiles, b.treeTiles);
    });

    test('arazi dolunca bir halka büyür, ağaç kaybolmaz', () {
      expect(ForestLayout.compute(trees: 16, liveTrees: 16, baseGrid: 4).n, 4);
      final l = ForestLayout.compute(trees: 17, liveTrees: 17, baseGrid: 4);
      expect(l.n, 5);
      expect(l.treeTiles.toSet(), hasLength(17));
    });

    test('30 canlı ağaçta gölet ortadaki 2×2\'yi kaplar ve atlanır', () {
      final l = ForestLayout.compute(trees: 30, liveTrees: 30, baseGrid: 6);
      expect(l.pondTiles, hasLength(4));
      expect(l.treeTiles.any(l.pondTiles.contains), isFalse);
      expect(l.n, 6);
      final l2 = ForestLayout.compute(trees: 33, liveTrees: 33, baseGrid: 6);
      expect(l2.n, 7);
    });

    test('her 2 canlı ağaçta 1 çiçek, 5\'ten itibaren', () {
      expect(
        ForestLayout.compute(trees: 4, liveTrees: 4, baseGrid: 6).flowerTiles,
        isEmpty,
      );
      final l = ForestLayout.compute(trees: 8, liveTrees: 6, baseGrid: 6);
      expect(l.flowerTiles, hasLength(3));
      expect(l.flowerTiles.any(l.treeTiles.contains), isFalse);
    });
  });

  test('canlanma eşikleri', () {
    expect(creaturesFor(4), isEmpty);
    expect(creaturesFor(5), {Creature.flowers});
    expect(creaturesFor(10), contains(Creature.orangeButterfly));
    expect(creaturesFor(15), contains(Creature.bee));
    expect(creaturesFor(20), contains(Creature.blueButterfly));
    expect(creaturesFor(30), containsAll([Creature.pond, Creature.secondBee]));
    expect(creaturesFor(49), isNot(contains(Creature.birds)));
    expect(creaturesFor(50), contains(Creature.birds));
  });

  test('gece 20:00–06:00', () {
    expect(isNight(DateTime(2026, 1, 1, 19, 59)), isFalse);
    expect(isNight(DateTime(2026, 1, 1, 20)), isTrue);
    expect(isNight(DateTime(2026, 1, 1, 5, 59)), isTrue);
    expect(isNight(DateTime(2026, 1, 1, 6)), isFalse);
  });
}
