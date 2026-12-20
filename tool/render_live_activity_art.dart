// Live Activity eklentisinin ağaç görsellerini üretir (tohum, fidan ve
// 8 türün genç/olgun hâli). Çalıştırma (proje kökünden):
//   flutter test tool/render_live_activity_art.dart
// Çıktı: ios/FidanLiveActivitySource/Assets.xcassets/tree_*.imageset
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:fidan/core/live_activity/live_activity.dart';
import 'package:fidan/core/rules/game_rules.dart';
import 'package:fidan/features/forest/art/art.dart';
import 'package:fidan/features/forest/art/tree_art.dart';
import 'package:fidan/features/timer/focus_timer.dart';
import 'package:flutter_test/flutter_test.dart';

const _dir = 'ios/FidanLiveActivitySource/Assets.xcassets';
const _px = 192.0; // 64 pt @3x

Future<void> _write(String name, ArtGroup art) async {
  final rec = ui.PictureRecorder();
  final canvas = ui.Canvas(rec);
  final s = _px / artViewBox.height;
  canvas.translate(_px / 2, -artViewBox.top * s);
  canvas.scale(s);
  paintArt(canvas, art, const ArtStyle(animate: false));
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
  test('Live Activity ağaç görselleri', () async {
    Directory(_dir).createSync(recursive: true);
    File('$_dir/Contents.json').writeAsStringSync(
      '{\n  "info" : {\n    "author" : "xcode",\n    "version" : 1\n  }\n}\n',
    );
    final names = <String>{};
    for (final sp in speciesCatalog) {
      for (final stage in TreeStage.values) {
        final name = liveTreeImage(sp.id, stage);
        if (names.add(name)) await _write(name, stageArt(sp.id, stage));
      }
    }
    expect(names, hasLength(18));
  });
}
