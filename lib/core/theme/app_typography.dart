import 'package:material_ui/material_ui.dart';

/// Tek yazı tipi: Nunito (uygulamaya gömülü, değişken kalınlıklı dosya).
abstract final class AppTypography {
  static const fontFamily = 'Nunito';

  static TextStyle _style(double size, double lineHeight, int weight) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: size,
      height: lineHeight / size,
      fontWeight: FontWeight.values[(weight ~/ 100) - 1],
      // Değişken yazı tipinde kalınlığı kesin uygulamak için.
      fontVariations: [FontVariation.weight(weight.toDouble())],
    );
  }

  /// Odak ekranındaki süre: 64/72, 800, sabit genişlikli rakamlar.
  static final timer = _style(
    64,
    72,
    800,
  ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

  /// Sayfa başlıkları: 28/34, 800.
  static final titleLarge = _style(28, 34, 800);

  /// Tanıtım başlığı: 30/36, 800 (EK D 1).
  static final display = _style(30, 36, 800);

  /// Tanıtım metni: 17/24.
  static final bodyLarge = _style(17, 24, 500);

  /// Kart başlıkları: 20/26, 700.
  static final titleMedium = _style(20, 26, 700);

  /// Normal metin: 16/24, 500.
  static final body = _style(16, 24, 500);

  /// Etiketler, grafik yazıları: 13/18, 600.
  static final small = _style(13, 18, 600);

  /// Ana buton yazısı: 17, 800 (EK D).
  static final button = _style(17, 22, 800);
}
