import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// [boundary] alanının görüntüsünü [path] dosyasındaki kayıtla karşılaştırır.
///
/// Mac ile GitHub'ın Linux'u kenar yumuşatmayı çok az farklı yapabilir. Bu
/// yüzden gözle görülmeyecek renk farkı sayılmaz; belirgin farklı pikseller de
/// binde biri geçemez. Kayıtları yenilemek için: `flutter test --update-goldens`.
Future<void> expectPicture(
  WidgetTester tester,
  RenderRepaintBoundary boundary,
  String path,
) async {
  final file = File(path);
  final result = await tester.runAsync(() async {
    final image = await boundary.toImage();
    if (autoUpdateGoldenFiles) {
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      file
        ..createSync(recursive: true)
        ..writeAsBytesSync(png!.buffer.asUint8List());
      return null;
    }
    final codec = await ui.instantiateImageCodec(file.readAsBytesSync());
    final saved = (await codec.getNextFrame()).image;
    return (
      size: (image.width, image.height),
      savedSize: (saved.width, saved.height),
      now: await _pixels(image),
      before: await _pixels(saved),
    );
  });
  if (result == null) return;
  expect(result.size, result.savedSize, reason: path);
  final (:changed, :biggest) = _compare(result.now, result.before);
  final total = result.now.length ~/ 4;
  expect(
    changed,
    lessThanOrEqualTo(total ~/ 1000),
    reason: '$path: $total pikselin $changed tanesi değişti, en büyük $biggest',
  );
}

Future<Uint8List> _pixels(ui.Image image) async =>
    (await image.toByteData())!.buffer.asUint8List();

({int changed, int biggest}) _compare(Uint8List a, Uint8List b) {
  const visible = 24;
  var changed = 0, biggest = 0;
  for (var i = 0; i < a.length; i += 4) {
    var diff = 0;
    for (var k = 0; k < 4; k++) {
      final d = (a[i + k] - b[i + k]).abs();
      if (d > diff) diff = d;
    }
    if (diff > visible) changed++;
    if (diff > biggest) biggest = diff;
  }
  return (changed: changed, biggest: biggest);
}
