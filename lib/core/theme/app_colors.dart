import 'package:material_ui/material_ui.dart';

/// Belgedeki renk tablosu (açık ve koyu tema). Tüm roller burada; ekranlar
/// renkleri `context.colors` üzerinden okur, koda renk kodu yazılmaz.
@immutable
class FidanColors extends ThemeExtension<FidanColors> {
  const FidanColors({
    required this.background,
    required this.surface,
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.breakColor,
    required this.coin,
    required this.text,
    required this.textSecondary,
    required this.error,
    required this.line,
    required this.streakBackground,
    required this.scene,
    required this.breakBackground,
    required this.breakRing,
    required this.breakTrack,
    required this.breathOuter,
    required this.breathInner,
    required this.badgeBackground,
    required this.badgeBorder,
  });

  /// Ekran arka planı.
  final Color background;

  /// Kartlar, alt sekme çubuğu, alt sayfalar.
  final Color surface;

  /// Ana renk (odak): Başlat butonu, zamanlayıcı halkası, seçili sekme.
  final Color primary;

  /// Ana renk üzerindeki metin.
  final Color onPrimary;

  /// Ana renk zemini: seçili çipler, açık vurgu alanları.
  final Color primaryContainer;

  /// Mola sırasında halka ve başlık.
  final Color breakColor;

  /// Coin ve rozet çerçevesi (üzerine koyu metin).
  final Color coin;

  /// Başlık ve gövde metni.
  final Color text;

  /// Açıklamalar, eksen yazıları.
  final Color textSecondary;

  /// Vazgeç, sil, uyarılar ve kuru ağaç.
  final Color error;

  /// Ayırıcılar, kart kenarları.
  final Color line;

  /// Seri rozeti zemini (EK D).
  final Color streakBackground;

  /// Açık yeşil sahne ve orman kartı zemini (EK D).
  final Color scene;

  /// Mola ekranı zemini (EK D).
  final Color breakBackground;

  /// Mola halkası ve butonu (EK D).
  final Color breakRing;

  /// Mola halkasının izi (EK D).
  final Color breakTrack;

  /// Nefes dairesi dış (EK D).
  final Color breathOuter;

  /// Nefes dairesi iç (EK D).
  final Color breathInner;

  /// Rozet kartı zemini (EK D).
  final Color badgeBackground;

  /// Rozet kartı kenarı (EK D).
  final Color badgeBorder;

  static const light = FidanColors(
    background: Color(0xFFF7F4EC),
    surface: Color(0xFFFFFFFF),
    primary: Color(0xFF2F6B4F),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFD7EADF),
    breakColor: Color(0xFF9C4F28),
    coin: Color(0xFFD9A441),
    text: Color(0xFF1C2621),
    textSecondary: Color(0xFF5B6660),
    error: Color(0xFFB4433A),
    line: Color(0xFFE4DFD3),
    streakBackground: Color(0xFFFFF1E3),
    scene: Color(0xFFE3F0E8),
    breakBackground: Color(0xFFFBF5EF),
    breakRing: Color(0xFFC9683A),
    breakTrack: Color(0xFFF1DED0),
    breathOuter: Color(0xFFF7D9C4),
    breathInner: Color(0xFFF2C3A3),
    badgeBackground: Color(0xFFFBF3DE),
    badgeBorder: Color(0xFFEEDBA8),
  );

  static const dark = FidanColors(
    background: Color(0xFF101714),
    surface: Color(0xFF18221D),
    primary: Color(0xFF7BC4A0),
    onPrimary: Color(0xFF101714),
    primaryContainer: Color(0xFF22392D),
    breakColor: Color(0xFFF0A672),
    coin: Color(0xFFD9A441),
    text: Color(0xFFE8EFEA),
    textSecondary: Color(0xFFA3B1A9),
    error: Color(0xFFE07A6E),
    line: Color(0xFF2A3630),
    streakBackground: Color(0xFF3A2A1E),
    scene: Color(0xFF1C2B23),
    breakBackground: Color(0xFF1A1512),
    breakRing: Color(0xFFF0A672),
    breakTrack: Color(0xFF3A2A22),
    breathOuter: Color(0xFF4A3326),
    breathInner: Color(0xFF6A4530),
    badgeBackground: Color(0xFF2E2817),
    badgeBorder: Color(0xFF5C4C25),
  );

  @override
  FidanColors copyWith({
    Color? background,
    Color? surface,
    Color? primary,
    Color? onPrimary,
    Color? primaryContainer,
    Color? breakColor,
    Color? coin,
    Color? text,
    Color? textSecondary,
    Color? error,
    Color? line,
    Color? streakBackground,
    Color? scene,
    Color? breakBackground,
    Color? breakRing,
    Color? breakTrack,
    Color? breathOuter,
    Color? breathInner,
    Color? badgeBackground,
    Color? badgeBorder,
  }) {
    return FidanColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      primaryContainer: primaryContainer ?? this.primaryContainer,
      breakColor: breakColor ?? this.breakColor,
      coin: coin ?? this.coin,
      text: text ?? this.text,
      textSecondary: textSecondary ?? this.textSecondary,
      error: error ?? this.error,
      line: line ?? this.line,
      streakBackground: streakBackground ?? this.streakBackground,
      scene: scene ?? this.scene,
      breakBackground: breakBackground ?? this.breakBackground,
      breakRing: breakRing ?? this.breakRing,
      breakTrack: breakTrack ?? this.breakTrack,
      breathOuter: breathOuter ?? this.breathOuter,
      breathInner: breathInner ?? this.breathInner,
      badgeBackground: badgeBackground ?? this.badgeBackground,
      badgeBorder: badgeBorder ?? this.badgeBorder,
    );
  }

  @override
  FidanColors lerp(ThemeExtension<FidanColors>? other, double t) {
    if (other is! FidanColors) return this;
    return FidanColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      primaryContainer: Color.lerp(
        primaryContainer,
        other.primaryContainer,
        t,
      )!,
      breakColor: Color.lerp(breakColor, other.breakColor, t)!,
      coin: Color.lerp(coin, other.coin, t)!,
      text: Color.lerp(text, other.text, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      error: Color.lerp(error, other.error, t)!,
      line: Color.lerp(line, other.line, t)!,
      streakBackground: Color.lerp(
        streakBackground,
        other.streakBackground,
        t,
      )!,
      scene: Color.lerp(scene, other.scene, t)!,
      breakBackground: Color.lerp(breakBackground, other.breakBackground, t)!,
      breakRing: Color.lerp(breakRing, other.breakRing, t)!,
      breakTrack: Color.lerp(breakTrack, other.breakTrack, t)!,
      breathOuter: Color.lerp(breathOuter, other.breathOuter, t)!,
      breathInner: Color.lerp(breathInner, other.breathInner, t)!,
      badgeBackground: Color.lerp(badgeBackground, other.badgeBackground, t)!,
      badgeBorder: Color.lerp(badgeBorder, other.badgeBorder, t)!,
    );
  }
}

/// Etiketlerin 8 rengi (colorIndex 0–7).
const tagColors = [
  Color(0xFF2F6B4F),
  Color(0xFFC9683A),
  Color(0xFF3F6E9A),
  Color(0xFFD9A441),
  Color(0xFF7A4E7E),
  Color(0xFF2E8C88),
  Color(0xFFB4536A),
  Color(0xFF6B7A70),
];
