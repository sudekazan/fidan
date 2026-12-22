import 'package:material_ui/material_ui.dart';

import '../../timer/focus_timer.dart';
import 'art.dart';
import 'art_data.g.dart';

/// EK A.3 renk paletleri: tür rengi → kuru ağaç rengi eşlemesi için.
class _Palette {
  const _Palette({
    required this.dark,
    this.mid,
    required this.light,
    required this.highlight,
    required this.trunk,
    required this.trunkShade,
    this.extra,
    this.particle,
  });
  final int dark;
  final int? mid;
  final int light;
  final int highlight;
  final int trunk;
  final int trunkShade;
  final int? extra;
  final int? particle;
}

const _palettes = {
  'cam': _Palette(
    dark: 0xFF24573F,
    light: 0xFF3E7D5C,
    highlight: 0xFF5E9C78,
    trunk: 0xFF7A5A3C,
    trunkShade: 0xFF5C432C,
  ),
  'zeytin': _Palette(
    dark: 0xFF5D6E4A,
    mid: 0xFF8A9B6E,
    light: 0xFFA9B78E,
    highlight: 0xFFCBD5B4,
    trunk: 0xFF7A5A3C,
    trunkShade: 0xFF5C432C,
    extra: 0xFF3E4A2F,
    particle: 0xFFA9B78E,
  ),
  'cinar': _Palette(
    dark: 0xFF2F6B3F,
    mid: 0xFF4F8A4B,
    light: 0xFF74A85F,
    highlight: 0xFFA5CF7F,
    trunk: 0xFF8C6B4C,
    trunkShade: 0xFF6B4F37,
    particle: 0xFF74A85F,
  ),
  'ihlamur': _Palette(
    dark: 0xFF4F7F3A,
    mid: 0xFF6E9F4E,
    light: 0xFF8DBA62,
    highlight: 0xFFC2DC8A,
    trunk: 0xFF7A5A3C,
    trunkShade: 0xFF5C432C,
    extra: 0xFFF0DC82,
    particle: 0xFF8DBA62,
  ),
  'sedir': _Palette(
    dark: 0xFF234C3C,
    light: 0xFF3B6F58,
    highlight: 0xFF5A8C74,
    trunk: 0xFF6B4A34,
    trunkShade: 0xFF4F3626,
  ),
  'mese': _Palette(
    dark: 0xFF3E5E2A,
    mid: 0xFF5B7F3A,
    light: 0xFF7C9E4E,
    highlight: 0xFFA9C46F,
    trunk: 0xFF6E5038,
    trunkShade: 0xFF523A28,
    extra: 0xFF8C5A2B,
    particle: 0xFF7C9E4E,
  ),
  'kiraz': _Palette(
    dark: 0xFFE58FA6,
    mid: 0xFFF2B8C6,
    light: 0xFFF8D3DC,
    highlight: 0xFFFFFFFF,
    trunk: 0xFF6B4A34,
    trunkShade: 0xFF4F3626,
    extra: 0xFFD9607E,
    particle: 0xFFF8C9D4,
  ),
  'erguvan': _Palette(
    dark: 0xFF8E3B66,
    mid: 0xFFB4507F,
    light: 0xFFCE6F9B,
    highlight: 0xFFE7A3C3,
    trunk: 0xFF6B4A34,
    trunkShade: 0xFF4F3626,
    particle: 0xFFCE6F9B,
  ),
  'akcaagac': _Palette(
    dark: 0xFFC2502E,
    mid: 0xFFE07A4F,
    light: 0xFFF2A15F,
    highlight: 0xFFF8C98A,
    trunk: 0xFF6E5038,
    trunkShade: 0xFF523A28,
    particle: 0xFFF2A15F,
  ),
  'manolya': _Palette(
    dark: 0xFFD9A3C8,
    mid: 0xFFEBC1DC,
    light: 0xFFF6DDEB,
    highlight: 0xFFFFFFFF,
    trunk: 0xFF7A5A3C,
    trunkShade: 0xFF5C432C,
  ),
  'karlicam': _Palette(
    dark: 0xFF24573F,
    light: 0xFF3E7D5C,
    highlight: 0xFF5E9C78,
    trunk: 0xFF7A5A3C,
    trunkShade: 0xFF5C432C,
    extra: 0xFFFFFFFF,
  ),
  'morsalkim': _Palette(
    dark: 0xFF7E6BB5,
    mid: 0xFF9C8BD0,
    light: 0xFFBBAEE3,
    highlight: 0xFFDDD5F4,
    trunk: 0xFF6B4A34,
    trunkShade: 0xFF4F3626,
  ),
};

/// Kuru ağaç paleti (EK A.3).
const _withered = _Palette(
  dark: 0xFF8F887E,
  mid: 0xFFA8A196,
  light: 0xFFBDB6AB,
  highlight: 0xFFCFC9BF,
  trunk: 0xFF8A7F73,
  trunkShade: 0xFF6E655B,
  particle: 0xFFA8A196,
);

final _art = <String, ArtGroup>{
  'cam': artPine,
  'zeytin': artOlive,
  'cinar': artPlane,
  'ihlamur': artLinden,
  'sedir': artCedar,
  'mese': artOak,
  'kiraz': artCherry,
  'erguvan': artJudas,
  'akcaagac': artMaple,
  'manolya': artMagnolia,
  'karlicam': artSnowPine,
  'morsalkim': artWisteria,
};

/// Türün olgun çizimi.
ArtGroup matureArt(String speciesId) => _art[speciesId] ?? artPine;

/// Aşamaya göre çizim. Tohum ve fidan tüm türlerde aynıdır; genç ağaç
/// olgunun 0,62 ölçeğidir.
ArtGroup stageArt(String speciesId, TreeStage stage) => switch (stage) {
  TreeStage.seed => artSeed,
  TreeStage.sapling => artSapling,
  TreeStage.young => ArtGroup(scale: 0.62, children: [matureArt(speciesId)]),
  TreeStage.mature => matureArt(speciesId),
};

/// Türün renklerini kuru ağaç paletine çeviren eşleme.
Color Function(Color) witherRecolor(String speciesId) {
  final p = _palettes[speciesId] ?? _palettes['cam']!;
  final map = <int, int>{
    p.dark: _withered.dark,
    if (p.mid != null) p.mid!: _withered.mid!,
    p.light: _withered.light,
    p.highlight: _withered.highlight,
    p.trunk: _withered.trunk,
    p.trunkShade: _withered.trunkShade,
    if (p.extra != null) p.extra!: _withered.mid!,
    if (p.particle != null) p.particle!: _withered.particle!,
    // Fidan aşamasının yaprakları.
    0xFF4F8A4B: _withered.mid!,
    0xFF74A85F: _withered.light,
    0xFFA5CF7F: _withered.highlight,
  };
  return (c) {
    final to = map[c.toARGB32()];
    return to == null ? c : Color(to);
  };
}

/// Ağaç çizimlerinin ortak koordinatı: viewBox -65 -146 130 160,
/// orijin gövdenin dibi.
const artViewBox = Rect.fromLTWH(-65, -146, 130, 160);
