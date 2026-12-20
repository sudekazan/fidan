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
