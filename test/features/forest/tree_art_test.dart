import 'dart:ui';

import 'package:fidan/core/rules/game_rules.dart';
import 'package:fidan/features/forest/art/art.dart';
import 'package:fidan/features/forest/art/art_data.g.dart';
import 'package:fidan/features/forest/art/tree_art.dart';
import 'package:fidan/features/forest/tree_view.dart';
import 'package:fidan/features/timer/focus_timer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('8 türün tüm aşamaları ve kuru hâli hatasız çizilir', () {
    for (final s in speciesCatalog) {
      for (final stage in TreeStage.values) {
        for (final withered in [false, true]) {
          final rec = PictureRecorder();
          paintArt(
            Canvas(rec),
            stageArt(s.id, stage),
            ArtStyle(time: 3.3, recolor: withered ? witherRecolor(s.id) : null),
          );
          rec.endRecording();
        }
      }
    }
  });

  test('canlılar ve çiçek hatasız çizilir', () {
    for (final art in [artButterfly, artBee, artBird, artFlower]) {
      final rec = PictureRecorder();
      paintArt(Canvas(rec), art, const ArtStyle(time: 1.2));
      rec.endRecording();
    }
  });

  test('olgun ağaç yaklaşık 130 birim yüksekliğinde, orijin gövdenin dibi', () {
    final b = matureArt('cinar').bounds;
    expect(b.bottom, closeTo(6, 1)); // gölge elipsi
    expect(b.top, lessThan(-110));
  });

  test('rüzgâr esintisi EK B anahtar kareleri', () {
    expect(gustDegrees(0), -1.5);
    expect(gustDegrees(7 * 0.58), closeTo(-1.5, 1e-9));
    expect(gustDegrees(7 * 0.66), closeTo(6, 1e-9));
    expect(gustDegrees(7 * 0.74), closeTo(-3, 1e-9));
    expect(gustDegrees(7 * 0.82), closeTo(2, 1e-9));
    expect(gustDegrees(7 * 0.95), closeTo(-1.5, 1e-9));
  });

  test('büyüme 0,55 → 1,08 → 1', () {
    expect(growthScale(0), closeTo(0.55, 1e-9));
    expect(growthScale(0.6), closeTo(1.08, 1e-9));
    expect(growthScale(1), 1);
  });

  test('kuru ağaç renkleri gri palete döner', () {
    final r = witherRecolor('kiraz');
    expect(r(const Color(0xFFE58FA6)), const Color(0xFF8F887E));
    expect(r(const Color(0xFF6B4A34)), const Color(0xFF8A7F73));
    expect(
      r(const Color(0xFF1C2621)),
      const Color(0xFF1C2621),
    ); // gölge değişmez
  });
}
