/// Boşluklar 4'ün katları. Ekran kenar boşluğu 20, kartlar arası 12.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double s = 8;
  static const double m = 12;
  static const double l = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;

  /// Ekran kenar boşluğu.
  static const double screen = 20;

  /// Kartlar arası boşluk.
  static const double cardGap = 12;

  /// En küçük dokunma alanı (48×48).
  static const double minTouch = 48;
}

/// Köşe yuvarlaklıkları.
abstract final class AppRadius {
  static const double chip = 999;
  static const double button = 16;
  static const double card = 20;
  static const double sheet = 28;
}
