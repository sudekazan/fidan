import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show immutable;

/// Şu anki zamanı veren fonksiyon. Testlerde sahte saat verilir.
typedef Clock = DateTime Function();

final clockProvider = Provider<Clock>((ref) => DateTime.now);

/// Ağacın büyüme aşamaları.
enum TreeStage { seed, sapling, young, mature }

/// Zaman damgasıyla çalışan zamanlayıcı. Saniye saymaz: her hesap
/// `başlangıç`, `planlanan süre` ve `şimdi` üzerinden yapılır. Böylece uygulama
/// arka plana atılınca, telefon yavaşlayınca ya da uygulama kapanıp açılınca
/// süre kaymaz.
///
/// [plannedDuration] boşsa kronometre modudur (yukarı sayar, bitmez).
/// Duraklatma yalnızca telefon araması içindir: arama süresince sayaç durur.
@immutable
class FocusTimer {
  const FocusTimer({
    required this.startedAt,
    this.plannedDuration,
    this.pausedTotal = Duration.zero,
    this.pausedAt,
  });

  /// Yeni bir seans başlatır.
  factory FocusTimer.start(DateTime now, {Duration? planned}) =>
      FocusTimer(startedAt: now, plannedDuration: planned);

  final DateTime startedAt;
  final Duration? plannedDuration;

  /// Önceki duraklamaların toplamı.
  final Duration pausedTotal;

  /// Şu an duraklatılmışsa duraklamanın başladığı an.
  final DateTime? pausedAt;

  bool get isStopwatch => plannedDuration == null;
  bool get isPaused => pausedAt != null;

  /// Duraklamalar düşülmüş geçen süre.
  Duration elapsed(DateTime now) {
    final currentPause = pausedAt == null
        ? Duration.zero
        : now.difference(pausedAt!);
    final e = now.difference(startedAt) - pausedTotal - currentPause;
    if (e.isNegative) return Duration.zero;
    final planned = plannedDuration;
    return planned != null && e > planned ? planned : e;
  }

  /// Planlanan bitiş anı. Duraklatılmışken kayar; kronometrede yoktur.
  DateTime? endsAt(DateTime now) {
    final planned = plannedDuration;
    if (planned == null) return null;
    final currentPause = pausedAt == null
        ? Duration.zero
        : now.difference(pausedAt!);
    return startedAt.add(planned + pausedTotal + currentPause);
  }

  /// Kalan süre: `bitiş − şimdi`, en az sıfır. Kronometrede boş.
  Duration? remaining(DateTime now) {
    final end = endsAt(now);
    if (end == null) return null;
    final r = end.difference(now);
    return r.isNegative ? Duration.zero : r;
  }

  bool isFinished(DateTime now) => remaining(now) == Duration.zero;

  /// 0–1 arası ilerleme. Kronometrede boş.
  double? progress(DateTime now) {
    final planned = plannedDuration;
    if (planned == null || planned == Duration.zero) return null;
    return elapsed(now).inMicroseconds / planned.inMicroseconds;
  }

  /// Ağaç aşaması: sürenin %0, %25, %60 ve %100'ünde bir sonrakine geçer.
  TreeStage stage(DateTime now) => stageFor(progress(now) ?? 0);

  static TreeStage stageFor(double progress) {
    if (progress >= 1) return TreeStage.mature;
    if (progress >= 0.6) return TreeStage.young;
    if (progress >= 0.25) return TreeStage.sapling;
    return TreeStage.seed;
  }

  FocusTimer pause(DateTime now) => isPaused
      ? this
      : FocusTimer(
          startedAt: startedAt,
          plannedDuration: plannedDuration,
          pausedTotal: pausedTotal,
          pausedAt: now,
        );

  FocusTimer resume(DateTime now) => !isPaused
      ? this
      : FocusTimer(
          startedAt: startedAt,
          plannedDuration: plannedDuration,
          pausedTotal: pausedTotal + now.difference(pausedAt!),
        );
}
