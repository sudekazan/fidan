// iOS açılış ekranındaki logoyu üretir (EK A.1 simgesi, 120 pt).
// Çalıştırma (proje kökünden):
//   flutter test tool/render_launch_image.dart
// Çıktı: ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage*.png
import 'dart:io';
import 'dart:ui' as ui;

import 'package:fidan/core/theme/app_colors.dart';
import 'package:fidan/features/farm/share_image.dart';
import 'package:flutter_test/flutter_test.dart';

const _dir = 'ios/Runner/Assets.xcassets/LaunchImage.imageset';
const _pt = 120.0;

void main() {
  test('açılış logosu', () async {
    for (final (scale, suffix) in [(1, ''), (2, '@2x'), (3, '@3x')]) {
      final px = _pt * scale;
      final rec = ui.PictureRecorder();
      paintLogo(
        ui.Canvas(rec),
        ui.Rect.fromLTWH(0, 0, px, px),
        ground: FidanColors.light.primary,
        ink: FidanColors.light.background,
      );
      final img = await rec.endRecording().toImage(px.toInt(), px.toInt());
      final png = await img.toByteData(format: ui.ImageByteFormat.png);
      File('$_dir/LaunchImage$suffix.png')
          .writeAsBytesSync(png!.buffer.asUint8List());
    }
  });
}
