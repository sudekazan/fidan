// Uygulama simgesini üretir (EK A.1): açık, koyu ve renklendirilmiş.
// Çalıştırma (proje kökünden):
//   flutter test tool/render_app_icon.dart
// Çıktı: ios/Runner/Assets.xcassets/AppIcon.appiconset/*.png ve canlı
// etkinliğin küçük görünümündeki logo (fidan_logo.png).
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:fidan/core/theme/app_colors.dart';
import 'package:fidan/features/farm/share_image.dart';
import 'package:flutter_test/flutter_test.dart';

const _dir = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';

void main() {
  test('canlı etkinlik logosu', _liveActivityLogo);

  test('uygulama simgesi', () async {
    final json =
        jsonDecode(File('$_dir/Contents.json').readAsStringSync()) as Map;
    for (final image in json['images'] as List) {
      final {'filename': String file, 'size': String size} = image as Map;
      final scale = int.parse(
        ((image['scale'] as String?) ?? '1x').replaceAll('x', ''),
      );
      final px = (double.parse(size.split('x').first) * scale).round();
      final (ground, ink) = switch (file) {
        'Icon-Dark.png' => (
          const ui.Color(0xFF101714),
          const ui.Color(0xFF7BC4A0),
        ),
        'Icon-Tinted.png' => (
          const ui.Color(0xFF1E1E1E),
          const ui.Color(0xFFD9D9D9),
        ),
        _ => (FidanColors.light.primary, FidanColors.light.background),
      };
      final rec = ui.PictureRecorder();
      paintLogo(
        ui.Canvas(rec),
        ui.Rect.fromLTWH(0, 0, px.toDouble(), px.toDouble()),
        ground: ground,
        ink: ink,
        corner: 0,
      );
      final img = await rec.endRecording().toImage(px, px);
      final rgba = await img.toByteData();
      File('$_dir/$file').writeAsBytesSync(_png(rgba!, px));
    }
  });
}

/// Zemini saydam logo; halka kenarlara dayanır, 22 pt'de okunur.
Future<void> _liveActivityLogo() async {
  const px = 192;
  // Simgede halkanın dış çapı kenarın %67'si.
  const side = px / 0.68;
  final rec = ui.PictureRecorder();
  paintLogo(
    ui.Canvas(rec),
    ui.Rect.fromCenter(
      center: const ui.Offset(px / 2, px / 2),
      width: side,
      height: side,
    ),
    ground: const ui.Color(0x00000000),
    ink: const ui.Color(0xFF7BC4A0),
    corner: 0,
  );
  final img = await rec.endRecording().toImage(px, px);
  final png = await img.toByteData(format: ui.ImageByteFormat.png);
  File(
    'ios/FidanLiveActivity/Assets.xcassets/fidan_logo.imageset/fidan_logo.png',
  ).writeAsBytesSync(png!.buffer.asUint8List());
}

/// Saydamlık kanalı olmayan PNG. App Store saydamlıklı simgeyi geri çevirir,
/// Flutter'ın kendi PNG çıktısı ise hep saydamlıklıdır.
Uint8List _png(ByteData rgba, int px) {
  final rows = BytesBuilder();
  for (var y = 0; y < px; y++) {
    rows.addByte(0);
    for (var x = 0; x < px; x++) {
      final i = (y * px + x) * 4;
      rows.add([for (var k = 0; k < 3; k++) rgba.getUint8(i + k)]);
    }
  }
  final out = BytesBuilder()..add([137, 80, 78, 71, 13, 10, 26, 10]);
  void chunk(String type, List<int> data) {
    final body = [...ascii.encode(type), ...data];
    out
      ..add(_u32(data.length))
      ..add(body)
      ..add(_u32(_crc(body)));
  }

  chunk('IHDR', [..._u32(px), ..._u32(px), 8, 2, 0, 0, 0]);
  chunk('IDAT', ZLibCodec(level: 9).encode(rows.takeBytes()));
  chunk('IEND', const []);
  return out.takeBytes();
}

List<int> _u32(int v) => [
  for (final s in [24, 16, 8, 0]) (v >> s) & 0xFF,
];

int _crc(List<int> data) {
  var c = 0xFFFFFFFF;
  for (final b in data) {
    c ^= b;
    for (var k = 0; k < 8; k++) {
      c = c & 1 == 1 ? (c >> 1) ^ 0xEDB88320 : c >> 1;
    }
  }
  return c ^ 0xFFFFFFFF;
}
