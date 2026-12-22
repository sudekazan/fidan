import 'package:fidan/data/database/app_database.dart';
import 'package:fidan/features/forest/forest_model.dart';
import 'package:fidan/features/stats/stats_model.dart';
import 'package:flutter_test/flutter_test.dart';

Session s(
  DateTime start, {
  int minutes = 25,
  SessionStatus status = SessionStatus.completed,
  String? tag,
}) => Session(
  id: '$start$minutes$status$tag',
  startedAt: start,
  mode: SessionMode.pomodoro,
  actualSeconds: minutes * 60,
  status: status,
  speciesId: 'cam',
  tagId: tag,
  coinsEarned: 0,
  cycleIndex: 0,
  blockingUsed: false,
  createdAt: start,
  updatedAt: start,
);

void main() {
  final week = Period.containing(PeriodKind.week, DateTime(2026, 12, 17));

  test('odak süresi kuruyanları saymaz, oran ikisine bakar', () {
    final st = PeriodStats.from(week, [
      s(DateTime(2026, 12, 14, 9), tag: 'a'),
      s(DateTime(2026, 12, 15, 23, 50), minutes: 40, tag: 'b'),
      s(DateTime(2026, 12, 16, 10), status: SessionStatus.withered),
      s(DateTime(2026, 12, 25, 10)), // dönem dışında
    ]);
    expect(st.focusMinutes, 65);
    expect(st.completed, 2);
    expect(st.withered, 1);
    expect(st.completionRate, closeTo(2 / 3, 1e-9));
    // Gece yarısını geçen seans başladığı güne (salı) yazılır.
    expect(st.buckets.length, 7);
    expect(st.buckets[0], (minutes: 25, sessions: 1));
    expect(st.buckets[1], (minutes: 40, sessions: 1));
    expect(st.tags.first.tagId, 'b');
    expect(st.tags.first.fraction, closeTo(40 / 65, 1e-9));
  });

  test('sütun sayısı: gün 24, ay günleri, yıl 12', () {
    expect(
      PeriodStats.bucketCount(
        Period.containing(PeriodKind.day, DateTime(2026)),
      ),
      24,
    );
    expect(
      PeriodStats.bucketCount(
        Period.containing(PeriodKind.month, DateTime(2026, 2, 3)),
      ),
      28,
    );
    expect(
      PeriodStats.bucketCount(
        Period.containing(PeriodKind.year, DateTime(2026)),
      ),
      12,
    );
  });

  test('önceki döneme göre fark', () {
    expect(changePercent(112, 100), 12);
    expect(changePercent(50, 100), -50);
    expect(changePercent(10, 0), isNull);
  });

  test('ısı haritası 5 seanstan azsa gizlenir', () {
    final now = DateTime(2026, 12, 17, 20);
    final four = [for (var i = 0; i < 4; i++) s(DateTime(2026, 12, 10 + i, 9))];
    expect(productiveHours(four, now), isNull);
    final grid = productiveHours([
      ...four,
      s(DateTime(2026, 12, 14, 9)),
      s(DateTime(2026, 10, 1, 9)), // 30 günden eski
    ], now)!;
    // 14 Aralık pazartesi → satır 0, saat 9.
    expect(grid[0][9], 25);
    expect(grid[3][9], 25); // 10 Aralık perşembe
    expect(grid.expand((r) => r).fold(0, (a, b) => a + b), 125);
  });
}
