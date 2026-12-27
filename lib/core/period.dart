import 'package:material_ui/material_ui.dart' show immutable;

/// İstatistik, koç ve paylaşımdaki dönem.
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

  /// Önceki dönemin [now] ile aynı noktası; bu dönem bittiyse sonu. Yarım
  /// kalan hafta, geçen haftanın tamamıyla değil aynı gün ve saatine kadarki
  /// kısmıyla kıyaslansın diye.
  DateTime previousUntil(DateTime now) {
    if (!now.isBefore(end)) return start;
    final p = previous.start;
    DateTime at(int month, int day) =>
        DateTime(p.year, month, day, now.hour, now.minute, now.second);
    final point = switch (kind) {
      PeriodKind.day => at(p.month, p.day),
      PeriodKind.week => at(p.month, p.day + (now.weekday - p.weekday) % 7),
      PeriodKind.month => at(p.month, now.day),
      PeriodKind.year => at(now.month, now.day),
    };
    // 31 Mart'ın şubatta karşılığı yok: şubatın tamamı sayılır.
    return point.isAfter(start) ? start : point;
  }

  bool contains(DateTime t) => !t.isBefore(start) && t.isBefore(end);

  @override
  bool operator ==(Object other) =>
      other is Period && other.kind == kind && other.start == start;

  @override
  int get hashCode => Object.hash(kind, start);
}
