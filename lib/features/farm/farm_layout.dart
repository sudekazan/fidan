import 'dart:math' as math;
import 'dart:ui';

/// Çiftlik haritasının sabit yerleri. Birim: taslaktaki piksel;
/// telefonda yakınlaştırma 1 iken 1 birim = 1 pt.
abstract final class FarmLayout {
  /// Kaydırılabilen dünya: çiftliğin dört yanında orman, çayır ve karşı kıyı.
  static const world = Rect.fromLTRB(-260, -130, 650, 1130);

  /// Açılışta görünen bölüm. Dünya bundan büyük olduğu için harita ilk
  /// andan itibaren her yöne kayar.
  static const frame = Rect.fromLTRB(-150, 30, 540, 930);

  /// Açılışta ekranın ortasına gelen nokta.
  static const home = Offset(203, 440);

  static const barn = Offset(270, 252);
  static const silo = Offset(214, 222);
  static const house = Offset(92, 236);
  static const chimney = Offset(81, 119);
  static const coop = Offset(376, 508);
  static const board = Offset(172, 652);
  static const bale = Offset(236, 318);

  /// Tarlanın ve çitlerin eşkenar dörtgen yarı ölçüleri.
  static const fieldHalf = Size(46, 25);
  static const cowPen = Offset(346, 366);
  static const cowPenHalf = Size(104, 56);
  static const henPen = Offset(346, 526);
  static const henPenHalf = Size(96, 51);

  /// 3 sütun × 2 sıra; ilk tarla en arkada.
  static Offset field(int index) {
    final i = index % 3, j = index ~/ 3;
    return Offset(60 + (i - j) * 46, 322 + (i + j) * 25);
  }

  /// Meyve bahçesi: 4 sütun × 3 sıra, sıralar kaydırmalı.
  static Offset tree(int index) {
    final col = index % 4, row = index ~/ 4;
    return Offset(164 - col * 58 - (row.isOdd ? 28 : 0), 512 + row * 42);
  }

  static Offset inDiamond(Offset center, Size half, double a, double b) =>
      Offset(
        center.dx + (a - b) * half.width,
        center.dy + (a + b - 1) * half.height,
      );

  static Path diamond(Offset c, Size half, {double inset = 1}) {
    final u = half.width * inset, v = half.height * inset;
    return Path()
      ..moveTo(c.dx, c.dy - v)
      ..lineTo(c.dx + u, c.dy)
      ..lineTo(c.dx, c.dy + v)
      ..lineTo(c.dx - u, c.dy)
      ..close();
  }

  static double _cover(Size viewport, Rect r) =>
      math.max(viewport.width / r.width, viewport.height / r.height);

  /// En uzak bakış. Dünyanın ekranı kapladığı ölçekten biraz büyük: tam
  /// kaplarsa bir yönde kayacak yer kalmaz.
  static double minScale(Size viewport) => _cover(viewport, world) * 1.2;

  static double homeScale(Size viewport) =>
      math.max(_cover(viewport, frame), minScale(viewport));
}
