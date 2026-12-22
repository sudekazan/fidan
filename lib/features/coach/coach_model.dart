import '../../data/database/app_database.dart';
import '../stats/stats_model.dart';

/// En verimli iki saatlik aralık, örn. "10:00–12:00"; seans yoksa null.
String? bestTwoHours(List<Session> sessions) {
  final byHour = List<int>.filled(24, 0);
  for (final s in sessions) {
    if (s.status != SessionStatus.completed) continue;
    byHour[s.startedAt.hour] += s.actualSeconds ~/ 60;
  }
  var best = -1;
  var bestMinutes = 0;
  for (var h = 0; h < 23; h++) {
    final m = byHour[h] + byHour[h + 1];
    if (m > bestMinutes) {
      bestMinutes = m;
      best = h;
    }
  }
  if (best < 0) return null;
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(best)}:00–${two(best + 2)}:00';
}

/// Haftalık yorum için koça gönderilen özet: yalnızca sayılar ve etiket adları.
Map<String, Object?> weeklySummary({
  required PeriodStats week,
  required PeriodStats previous,
  required List<Session> sessions,
  required Map<String, Tag> tags,
  required int streak,
}) => {
  'focusMinutes': week.focusMinutes,
  'completed': week.completed,
  'withered': week.withered,
  'changePercent': changePercent(week.focusMinutes, previous.focusMinutes),
  'bestHours': bestTwoHours(sessions),
  'tags': [
    for (final t in week.tags.take(5))
      if (t.tagId != null && tags[t.tagId] != null)
        {'name': tags[t.tagId]!.name, 'minutes': t.minutes},
  ],
  'streak': streak,
};
