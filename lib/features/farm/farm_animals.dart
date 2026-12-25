import 'dart:math' as math;
import 'dart:ui';

import 'farm_layout.dart';

/// Bir hayvanın o andaki hâli. Zamandan hesaplanır, durum tutulmaz.
class AnimalPose {
  const AnimalPose({
    required this.position,
    required this.facingRight,
    required this.walking,
    required this.stride,
    required this.headDown,
  });

  final Offset position;
  final bool facingRight;
  final bool walking;

  /// Yürüyüş fazı (radyan).
  final double stride;

  /// 0: baş yukarıda, 1: otluyor ya da yem gagalıyor.
  final double headDown;
}

double _hash(int a, int b, int c) {
  final v = math.sin(a * 127.1 + b * 311.7 + c * 74.7) * 43758.5453;
  return v - v.floorToDouble();
}

double _smooth(double t) => t * t * (3 - 2 * t);

/// Çitin içinde gezen hayvan: bir noktaya yürür, durup otlar, sonra
/// yenisine yürür. Her hayvanın kendi köşesi vardır; üst üste binmezler.
class Wanderer {
  Wanderer({
    required this.index,
    required int count,
    required this.pen,
    required this.half,
    required this.period,
    required this.speed,
    required this.strideLength,
    required this.pecks,
    this.backMargin = 0.08,
  }) : _columns = math.max(1, math.sqrt(count).ceil()) {
    _rows = (count / _columns).ceil();
  }

  final int index;
  final Offset pen;
  final Size half;

  /// Bir yürü–otla turunun süresi (sn).
  final double period;

  /// Birim/sn.
  final double speed;
  final double strideLength;

  /// Tavuk gibi hızlı mı gagalar, inek gibi yavaş mı otlar?
  final bool pecks;

  /// Çitin arka kenarından uzaklık (kümesin önünde kalsınlar).
  final double backMargin;

  final int _columns;
  late final int _rows;

  Offset _stop(int k) {
    final a = (index % _columns + 0.25 + 0.5 * _hash(index, k, 1)) / _columns;
    final b = (index ~/ _columns + 0.25 + 0.5 * _hash(index, k, 2)) / _rows;
    // Kenarlarda çite girmesin.
    return FarmLayout.inDiamond(
      pen,
      half,
      0.06 + a * 0.86,
      backMargin + b * (0.94 - backMargin),
    );
  }

  AnimalPose at(double time) {
    final t = time + _hash(index, 0, 3) * period + period;
    final k = (t / period).floor();
    final local = t - k * period;
    final from = _stop(k), to = _stop(k + 1);
    final distance = (to - from).distance;
    final walkFor = math.min(distance / speed, period * 0.6);
    final right = to.dx >= from.dx;
    if (local < walkFor) {
      final u = _smooth(local / walkFor);
      return AnimalPose(
        position: Offset.lerp(from, to, u)!,
        facingRight: right,
        walking: true,
        stride: u * distance / strideLength * 2 * math.pi,
        headDown: 0,
      );
    }
    final rest = (local - walkFor) / (period - walkFor);
    double head;
    if (pecks) {
      // Dur, iki kez gagala, bekle, bir daha gagala.
      final p = (rest * 5) % 1;
      final active = rest > 0.15 && rest < 0.55 || rest > 0.75 && rest < 0.95;
      head = active ? math.pow(math.sin(p * math.pi), 2).toDouble() : 0;
    } else {
      head = rest < 0.15
          ? 0
          : rest < 0.27
          ? _smooth((rest - 0.15) / 0.12)
          : rest < 0.8
          ? 1 - 0.12 * (0.5 - 0.5 * math.cos((rest - 0.27) * 40))
          : rest < 0.92
          ? 1 - _smooth((rest - 0.8) / 0.12)
          : 0;
    }
    return AnimalPose(
      position: to,
      facingRight: right,
      walking: false,
      stride: 0,
      headDown: head.clamp(0, 1),
    );
  }
}
