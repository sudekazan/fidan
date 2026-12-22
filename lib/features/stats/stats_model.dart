import '../../data/database/app_database.dart';
import '../forest/forest_model.dart';

/// Ücretsiz sürümde istatistiklerin kapsadığı gün sayısı (bugün dahil).
const freeStatsDays = 30;

/// Grafikteki bir sütun: dakika ve seans sayısı.
typedef StatBucket = ({int minutes, int sessions});

/// Etiket dağılımındaki bir satır; [tagId] boşsa etiketsiz.
typedef TagShare = ({String? tagId, int minutes, double fraction});

/// Seçili dönemin istatistikleri (belge "İstatistikler").
/// - Odak süresi: tamamlanan seansların (kronometre dahil) dakikaları;
///   kuruyanlar eklenmez, yalnızca tamamlama oranında görünür.
/// - Gece yarısını geçen seans başladığı güne yazılır.
class PeriodStats {
  PeriodStats._({
    required this.focusMinutes,
    required this.completed,
    required this.withered,
    required this.buckets,
    required this.tags,
  });

  factory PeriodStats.from(Period period, List<Session> sessions) {
    final buckets = List<StatBucket>.filled(bucketCount(period), (
      minutes: 0,
      sessions: 0,
    ));
    var focus = 0;
    var completed = 0;
    var withered = 0;
    final byTag = <String?, int>{};
    for (final s in sessions) {
      if (!period.contains(s.startedAt)) continue;
      if (s.status == SessionStatus.withered) {
        withered++;
        continue;
      }
      if (s.status != SessionStatus.completed) continue;
      completed++;
      final m = s.actualSeconds ~/ 60;
      focus += m;
      byTag[s.tagId] = (byTag[s.tagId] ?? 0) + m;
      final i = bucketIndex(period, s.startedAt);
      final b = buckets[i];
      buckets[i] = (minutes: b.minutes + m, sessions: b.sessions + 1);
    }
    final tags = [
      for (final e in byTag.entries)
        if (e.value > 0)
          (
            tagId: e.key,
            minutes: e.value,
            fraction: focus == 0 ? 0.0 : e.value / focus,
          ),
    ]..sort((a, b) => b.minutes.compareTo(a.minutes));
    return PeriodStats._(
      focusMinutes: focus,
      completed: completed,
      withered: withered,
      buckets: buckets,
      tags: tags,
    );
  }

  final int focusMinutes;
  final int completed;
  final int withered;
  final List<StatBucket> buckets;
  final List<TagShare> tags;

  /// Tamamlanan / (tamamlanan + kuruyan); hiç seans yoksa boş.
  double? get completionRate {
    final total = completed + withered;
    return total == 0 ? null : completed / total;
  }

  /// Gün: 24 saat · Hafta: 7 gün · Ay: ayın günleri · Yıl: 12 ay.
  static int bucketCount(Period p) => switch (p.kind) {
    PeriodKind.day => 24,
    PeriodKind.week => 7,
    PeriodKind.month => DateTime(p.start.year, p.start.month + 1, 0).day,
    PeriodKind.year => 12,
  };

  static int bucketIndex(Period p, DateTime t) => switch (p.kind) {
    PeriodKind.day => t.hour,
    // Takvim günü farkı (yaz saati geçişinde de doğru).
    PeriodKind.week => DateTime.utc(
      t.year,
      t.month,
      t.day,
    ).difference(DateTime.utc(p.start.year, p.start.month, p.start.day)).inDays,
    PeriodKind.month => t.day - 1,
    PeriodKind.year => t.month - 1,
  };
}

/// Önceki döneme göre fark yüzdesi (örn. +12). Önceki dönem boşsa null.
int? changePercent(int current, int previous) {
  if (previous == 0) return null;
  return ((current - previous) * 100 / previous).round();
}

/// En verimli saatler: son 30 günde haftanın günü × saat dakika toplamı.
/// Satırlar [firstWeekday]'den başlar (1 = pazartesi). En az 5 seans
/// yoksa null (ısı haritası gizlenir).
List<List<int>>? productiveHours(
  List<Session> sessions,
  DateTime now, {
  int firstWeekday = 1,
}) {
  final from = DateTime(now.year, now.month, now.day - 29);
  final grid = [for (var d = 0; d < 7; d++) List<int>.filled(24, 0)];
  var count = 0;
  for (final s in sessions) {
    if (s.status != SessionStatus.completed) continue;
    if (s.startedAt.isBefore(from) || s.startedAt.isAfter(now)) continue;
    count++;
    final row = (s.startedAt.weekday - firstWeekday) % 7;
    grid[row][s.startedAt.hour] += s.actualSeconds ~/ 60;
  }
  return count < 5 ? null : grid;
}
