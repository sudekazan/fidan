import 'package:fidan/features/timer/focus_timer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final t0 = DateTime(2026, 12, 21, 10);
  DateTime at(int seconds) => t0.add(Duration(seconds: seconds));
  const min25 = Duration(minutes: 25);

  group('Pomodoro', () {
    final timer = FocusTimer.start(t0, planned: min25);

    test('kalan süre bitiş − şimdi ile hesaplanır', () {
      expect(timer.remaining(t0), min25);
      expect(timer.remaining(at(60)), const Duration(minutes: 24));
      expect(timer.endsAt(t0), at(1500));
    });

    test('arka planda geçen süre kaybolmaz (aradaki anlar sorulmasa da)', () {
      // Uygulama 20 dakika hiç çalışmasa bile sonuç doğru.
      expect(timer.remaining(at(1200)), const Duration(minutes: 5));
    });

    test('tam zamanında biter, sonra eksiye düşmez', () {
      expect(timer.isFinished(at(1499)), isFalse);
      expect(timer.isFinished(at(1500)), isTrue);
      expect(timer.remaining(at(9999)), Duration.zero);
      expect(timer.elapsed(at(9999)), min25);
      expect(timer.progress(at(9999)), 1);
    });

    test('uygulama kapanıp açılınca aynı veriden aynı durum çıkar', () {
      final restored = FocusTimer(startedAt: t0, plannedDuration: min25);
      expect(restored.remaining(at(700)), timer.remaining(at(700)));
    });

    test('saat geri giderse geçen süre eksi olmaz', () {
      expect(
        timer.elapsed(t0.subtract(const Duration(minutes: 1))),
        Duration.zero,
      );
    });
  });

  group('Ağaç aşamaları', () {
    final timer = FocusTimer.start(t0, planned: const Duration(seconds: 100));

    test('%0, %25, %60 ve %100 sınırları', () {
      expect(timer.stage(at(0)), TreeStage.seed);
      expect(timer.stage(at(24)), TreeStage.seed);
      expect(timer.stage(at(25)), TreeStage.sapling);
      expect(timer.stage(at(59)), TreeStage.sapling);
      expect(timer.stage(at(60)), TreeStage.young);
      expect(timer.stage(at(99)), TreeStage.young);
      expect(timer.stage(at(100)), TreeStage.mature);
    });
  });

  group('Telefon araması (duraklatma)', () {
    test('arama süresince sayaç durur, sonra kaldığı yerden devam eder', () {
      var timer = FocusTimer.start(t0, planned: min25);
      timer = timer.pause(at(300)); // 5. dakikada arama geldi
      expect(timer.remaining(at(300)), const Duration(minutes: 20));
      expect(
        timer.remaining(at(420)),
        const Duration(minutes: 20),
      ); // 2 dk arama
      timer = timer.resume(at(420));
      expect(timer.remaining(at(420)), const Duration(minutes: 20));
      expect(timer.endsAt(at(420)), at(1620)); // bitiş 2 dk kaydı
      expect(timer.isFinished(at(1619)), isFalse);
      expect(timer.isFinished(at(1620)), isTrue);
    });

    test('iki kez duraklatma ya da sürmeyen sayacı sürdürme etkisizdir', () {
      final timer = FocusTimer.start(t0, planned: min25).pause(at(10));
      expect(timer.pause(at(20)).pausedAt, at(10));
      final running = FocusTimer.start(t0, planned: min25);
      expect(identical(running.resume(at(5)), running), isTrue);
    });

    test('birden fazla arama toplanır', () {
      var timer = FocusTimer.start(t0, planned: min25);
      timer = timer.pause(at(100)).resume(at(160)); // 1 dk
      timer = timer.pause(at(500)).resume(at(530)); // 30 sn
      expect(timer.pausedTotal, const Duration(seconds: 90));
      expect(timer.endsAt(at(600)), at(1590));
    });
  });

  group('Kronometre', () {
    final timer = FocusTimer.start(t0);

    test('yukarı sayar, kalan süre ve bitiş yoktur', () {
      expect(timer.isStopwatch, isTrue);
      expect(timer.elapsed(at(754)), const Duration(seconds: 754));
      expect(timer.remaining(at(754)), isNull);
      expect(timer.endsAt(at(754)), isNull);
      expect(timer.progress(at(754)), isNull);
      expect(timer.isFinished(at(99999)), isFalse);
    });

    test('duraklatılınca durur', () {
      final paused = timer.pause(at(60));
      expect(paused.elapsed(at(200)), const Duration(seconds: 60));
      expect(
        paused.resume(at(200)).elapsed(at(260)),
        const Duration(seconds: 120),
      );
    });
  });
}
