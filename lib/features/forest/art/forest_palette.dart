import 'package:material_ui/material_ui.dart';

/// EK C arazi renkleri ve EK A.6 süs renkleri (çizim verisi).
abstract final class ForestPalette {
  static const landTop = Color(0xFFCFE2B8);
  static const landLeft = Color(0xFF8DB06B);
  static const landRight = Color(0xFF7A9E5C);
  static const grid = Color(0xFFBBD3A0);
  static const soil = Color(0xFF9C7A55);

  static const pondOuter = Color(0xFF7FB7C9);
  static const pondInner = Color(0xFF9CCADA);
  static const sun = Color(0xFFF6D77A);
  static const cloud = Color(0xFFFFFFFF);
  static const wind = Color(0xFFFFFFFF);
  static const firefly = Color(0xFFF6D77A);

  /// Gece ve koyu temada sahnenin üstüne serilen ton.
  static const night = Color(0xFF1C2621);

  /// Çiçek renkleri sırayla (EK C).
  static const flowers = [
    Color(0xFFF2B8C6),
    Color(0xFFF0DC82),
    Color(0xFFFFFFFF),
    Color(0xFFCE6F9B),
  ];

  /// Mavi kelebek (EK A.6): turuncu → mavi.
  static const butterflyOrange = Color(0xFFE58A3A);
  static const butterflyOrangeLight = Color(0xFFF2B56B);
  static const butterflyBlue = Color(0xFF6FA8DC);
  static const butterflyBlueLight = Color(0xFFA9CDEE);
}
