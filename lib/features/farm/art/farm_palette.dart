import 'package:material_ui/material_ui.dart';

/// Çiftlik zemininin renkleri (onaylanan taslaktan, çizim verisi).
abstract final class FarmPalette {
  static const grass = Color(0xFFA9D693);
  static const grassLight = Color(0xFFB4DD9F);
  static const grassDark = Color(0xFF9FCF88);
  static const penGrass = Color(0xFFA5CF93);

  static const bank = Color(0xFFDCC893);
  static const waterDeep = Color(0xFF7FC4D3);
  static const water = Color(0xFF93D2DE);
  static const shimmer = Color(0xFFFFFFFF);

  static const roadEdge = Color(0xFFCDB37D);
  static const road = Color(0xFFEBD8AC);
  static const plank = Color(0xFFB78552);
  static const plankLine = Color(0xFF8C6038);

  static const soilTop = Color(0xFFA97B55);
  static const soilLeft = Color(0xFF7E573A);
  static const soilRight = Color(0xFF8F6645);
  static const furrow = Color(0xFF8B6140);

  /// Satın alınmamış arazi: zemin ve otlar.
  static const wild = Color(0xFF86BA74);
  static const wildNext = Color(0xFF97C985);
  static const tuft = Color(0xFF6FA562);

  /// Düzenlemede kare çizgileri; uygun ve dolu yer.
  static const grid = Color(0xFFFFFFFF);
  static const fits = Color(0xFFCDF2B0);
  static const blocked = Color(0xFFE58A7B);

  static const signBoard = Color(0xFFA9754A);
  static const signEdge = Color(0xFF7A5233);
  static const signOpen = Color(0xFF2F6B4F);
  static const signText = Color(0xFFFFFFFF);

  static const lanternGlow = Color(0xFFFBE09A);

  /// Gecenin çarpan rengi: beyazlar bu renge döner.
  static const moonlight = Color(0xFF7D90B4);

  static const fenceRail = Color(0xFFE9D9B8);
  static const fencePost = Color(0xFFCDB588);

  /// Parselleri ayıran çit.
  static const parcelRail = Color(0xFFA9754A);
  static const parcelPost = Color(0xFF7A5233);
  static const parcelTop = Color(0xFFC99A6B);

  static const shadow = Color(0xFF2B4A2A);
  static const smoke = Color(0xFFFFFFFF);

  static const bubble = Color(0xFFFFFFFF);
  static const bubbleRing = Color(0xFFD9A441);

  static const stem = Color(0xFF5E9A5B);
  static const pollen = Color(0xFFF0BE48);
  static const flowers = [
    Color(0xFFFFFFFF),
    Color(0xFFF2A0B0),
    Color(0xFFF0C75A),
  ];
}
