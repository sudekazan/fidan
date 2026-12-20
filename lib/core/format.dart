import 'package:intl/intl.dart';

import '../features/forest/forest_model.dart';
import '../l10n/l10n.dart';

/// Zamanlayıcı biçimi: 25:00, 1:05:00.
String formatClock(Duration d) {
  final total = d.inSeconds < 0 ? 0 : d.inSeconds;
  final h = total ~/ 3600;
  final m = (total % 3600) ~/ 60;
  final s = total % 60;
  String two(int v) => v.toString().padLeft(2, '0');
  return h > 0 ? '$h:${two(m)}:${two(s)}' : '${two(m)}:${two(s)}';
}

/// Okunur süre: "50 dk", "7 sa 05 dk".
String formatMinutes(AppLocalizations l10n, int minutes) {
  if (minutes < 60) return l10n.minutes(minutes);
  return l10n.hoursMinutes(
    minutes ~/ 60,
    (minutes % 60).toString().padLeft(2, '0'),
  );
}

/// Dönem başlığı: "Thu, Dec 17", "Dec 14–20", "December 2026", "2026".
String formatPeriod(Period p, String locale) {
  final last = p.end.subtract(const Duration(days: 1));
  switch (p.kind) {
    case PeriodKind.day:
      return DateFormat.MMMEd(locale).format(p.start);
    case PeriodKind.week:
      if (p.start.month != last.month) {
        final f = DateFormat.MMMd(locale);
        return '${f.format(p.start)} – ${f.format(last)}';
      }
      final mon = DateFormat.MMM(locale).format(p.start);
      final days = '${p.start.day}–${last.day}';
      final dayFirst = DateFormat.MMMd(locale).pattern!.trim().startsWith('d');
      return dayFirst ? '$days $mon' : '$mon $days';
    case PeriodKind.month:
      return DateFormat.yMMMM(locale).format(p.start);
    case PeriodKind.year:
      return DateFormat.y(locale).format(p.start);
  }
}
