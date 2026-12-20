import 'package:fidan/core/theme/app_colors.dart';
import 'package:fidan/core/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// WCAG kontrast oranı.
double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  test('Her iki temada da Fidan renkleri bağlı', () {
    expect(AppTheme.light.extension<FidanColors>(), FidanColors.light);
    expect(AppTheme.dark.extension<FidanColors>(), FidanColors.dark);
    expect(AppTheme.light.scaffoldBackgroundColor, const Color(0xFFF7F4EC));
    expect(AppTheme.dark.scaffoldBackgroundColor, const Color(0xFF101714));
  });

  for (final entry in {
    'açık': FidanColors.light,
    'koyu': FidanColors.dark,
  }.entries) {
    final c = entry.value;
    test('${entry.key} temada metin renkleri 4,5:1 kontrastı geçer', () {
      for (final bg in [c.background, c.surface]) {
        expect(contrast(c.text, bg), greaterThanOrEqualTo(4.5));
        expect(contrast(c.textSecondary, bg), greaterThanOrEqualTo(4.5));
        expect(contrast(c.primary, bg), greaterThanOrEqualTo(4.5));
      }
      expect(contrast(c.onPrimary, c.primary), greaterThanOrEqualTo(4.5));
    });
  }
}
