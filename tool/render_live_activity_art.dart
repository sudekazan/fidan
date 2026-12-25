// Live Activity eklentisinin ürün ve tarla görsellerini üretir. Çalıştırma (proje kökünden):
//   flutter test tool/render_live_activity_art.dart
// Çıktı: ios/FidanLiveActivity/Assets.xcassets/farm_*.imageset
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:fidan/core/live_activity/live_activity.dart';
import 'package:fidan/core/rules/farm_rules.dart';
import 'package:fidan/features/farm/farm_outlook.dart';
import 'package:fidan/features/farm/farm_thing_view.dart';
import 'package:flutter_test/flutter_test.dart';

const _dir = 'ios/FidanLiveActivity/Assets.xcassets';
const _px = 192.0; // 64 pt @3x

Future<void> _write(String name, FarmProduct? product) async {
  final rec = ui.PictureRecorder();
  final painter = product == null
      ? const FarmOfferView(kind: OfferKind.field).painter
      : FarmIcon(product.icon).painter;
  painter.paint(ui.Canvas(rec), const ui.Size.square(_px));
  final img = await rec.endRecording().toImage(_px.toInt(), _px.toInt());
  final png = await img.toByteData(format: ui.ImageByteFormat.png);
  final set = Directory('$_dir/$name.imageset')..createSync(recursive: true);
  File('${set.path}/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
  File('${set.path}/Contents.json').writeAsStringSync(
    const JsonEncoder.withIndent('  ').convert({
      'images': [
        {'filename': '$name.png', 'idiom': 'universal', 'scale': '3x'},
      ],
      'info': {'author': 'xcode', 'version': 1},
    }),
  );
}

void main() {
  testWidgets('Live Activity ürün görselleri', (tester) async {
    for (final p in [null, ...FarmProduct.values]) {
      await tester.runAsync(() => _write(liveFarmImage(p), p));
    }
  });
}
