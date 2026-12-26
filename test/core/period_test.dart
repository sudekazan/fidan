import 'package:fidan/core/period.dart';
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
  });
}
