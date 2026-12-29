import 'dart:math' as math;

import '../forest/art/art.dart';
import 'farm_layout.dart';

// Haritadaki hareketlerin zamana bağlı hesapları. Hiçbiri çizim yapmaz.

/// Hazır mahsulün "beni topla" hareketi: iki kez hafifçe büyüyüp küçülür,
/// sonra dinlenir. 1 olağan boydur.
double ripePulse(double t) {
  final p = t % 2.4;
  if (p >= 1.2) return 1;
  final swell = math.sin(p / 1.2 * 2 * math.pi);
  return 1 + 0.13 * swell * swell * (1 - 0.3 * p);
}

/// Dokunulan hayvanın iki küçük zıplaması; [since] basılmasından beri geçen
/// saniye. 0 yerdedir.
double hopHeight(double since) {
  final p = since / 0.7;
  if (p < 0 || p >= 1) return 0;
  return math.sin((p * 2 % 1) * math.pi) * (p < 0.5 ? 1 : 0.5);
}

/// Rüzgârın [x] konumundaki açısı (radyan); soldan sağa dalga gibi geçer.
double windAngle(double x, double t) =>
    gustDegrees(t - (x - FarmLayout.world.left) / 700 * 1.2) * math.pi / 180;
