import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../core/rules/farm_rules.dart';
import '../../core/theme/app_typography.dart';
import '../forest/art/art.dart';
import '../forest/art/art_data.g.dart';
import '../forest/art/forest_palette.dart';
import 'art/farm_palette.dart';
import 'farm_layout.dart';
import 'farm_model.dart';
import 'farm_placement.dart';
import 'farm_sprites.dart';

// Çiftliğin üstüne gelen küçük efektler: ışık, su, duman, böcek ve balonlar.

/// Evin haritadaki ölçeği; pencere ışığı da buna uyar.
const houseScale = 0.92;

/// Toplanınca yükselip kaybolan "+3".
class FarmPop {
  FarmPop(this.at, int coins, this.start)
    : text = TextPainter(
        text: TextSpan(
          text: '+$coins',
          style: AppTypography.small.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: FarmPalette.signText,
            shadows: const [
              Shadow(color: FarmPalette.signOpen, blurRadius: 3),
              Shadow(color: FarmPalette.signOpen, blurRadius: 3),
            ],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

  static const seconds = 1.3;
  final Offset at;
  final double start;
  final TextPainter text;
}

/// Ay ışığı her şeyi maviye çeker; evin pencereleri ve fenerler yanar.
void paintNight(Canvas canvas, List<FarmItem> items) {
  canvas.drawRect(
    FarmLayout.world,
    Paint()
      ..color = FarmPalette.moonlight
      ..blendMode = BlendMode.multiply,
  );
  void glow(Offset at, double radius, double strength) => canvas.drawCircle(
    at,
    radius,
    Paint()
      ..blendMode = BlendMode.plus
      ..shader = ui.Gradient.radial(at, radius, [
        FarmPalette.lanternGlow.withValues(alpha: strength),
        FarmPalette.lanternGlow.withValues(alpha: 0),
      ]),
  );
  for (final i in items) {
    final at = FarmLayout.center(i);
    switch (i.thing) {
      case FarmThing.lantern:
        glow(at - const Offset(0, 40), 74, 0.55);
      case FarmThing.house:
        canvas
          ..save()
          ..translate(at.dx, at.dy)
          ..scale(houseScale)
          ..drawPath(_windows, Paint()..color = FarmPalette.lanternGlow)
          ..restore();
        glow(at + const Offset(-22, -18), 52, 0.35);
        glow(at + const Offset(23, -52), 30, 0.3);
      default:
        break;
    }
  }
}

/// Ev çizimindeki camlar.
final _windows = Path()
  ..addPolygon(const [
    Offset(-40, -18),
    Offset(-40, -38),
    Offset(-24, -30),
    Offset(-24, -10),
  ], true)
  ..addPolygon(const [
    Offset(-18, -7),
    Offset(-18, -27),
    Offset(-7, -21.5),
    Offset(-7, -1.5),
  ], true)
  ..addOval(Rect.fromCircle(center: const Offset(25, -57), radius: 7));

/// Kelebeklerin yerine gece ateş böcekleri; hareket kapalıyken yerlerinde
/// yanık durur.
void paintFireflies(Canvas canvas, double t, {required bool animate}) {
  for (var k = 0; k < 14; k++) {
    final u = (animate ? t * 0.22 : 0.0) + k * 1.7;
    final at =
        Offset(20.0 + k * 67 % 420, 330.0 + k * 131 % 380) +
        Offset(math.sin(u) * 26, math.sin(u * 1.7 + 1) * 14);
    final light = animate ? 0.5 + 0.5 * math.sin(t * 1.6 + k * 2.4) : 0.8;
    canvas
      ..drawCircle(
        at,
        6,
        Paint()
          ..color = FarmPalette.lanternGlow.withValues(alpha: 0.22 * light),
      )
      ..drawCircle(
        at,
        1.8,
        Paint()..color = FarmPalette.lanternGlow.withValues(alpha: light),
      );
  }
}

/// Derenin kıvrımını izleyen parıltıların yeri ve uzunluğu.
final _shimmer = [
  for (var k = 0; k < 26; k++)
    if (FarmLayout.world.left + (k + 0.4) * FarmLayout.world.width / 26
        case final x)
      (
        Offset(x, FarmLayout.shoreAt(x) + 48 + (k * 7 % 5) * 23),
        24.0 + k * 5 % 12,
      ),
];

void paintShimmer(Canvas canvas, double t, {required bool animate}) {
  final lines = _shimmer;
  for (var k = 0; k < lines.length; k++) {
    final (at, width) = lines[k];
    final drift = animate ? math.sin(t * 0.5 + k * 1.3) * 7 : 0.0;
    final glow = animate ? 0.45 + 0.3 * math.sin(t * 1.1 + k * 2.1) : 0.6;
    final a = at + Offset(drift, 0);
    canvas.drawLine(
      a,
      a + Offset(width, 0),
      Paint()
        ..color = FarmPalette.shimmer.withValues(alpha: glow)
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
  }
}

/// Evin bacasından yükselen duman.
void paintSmoke(Canvas canvas, Offset chimney, double t) {
  for (var k = 0; k < 3; k++) {
    final p = (t / 4.5 + k / 3) % 1;
    canvas.drawCircle(
      chimney + Offset(math.sin(p * 4 + k) * 5 + p * 12, -4 - p * 42),
      3.5 + p * 7,
      Paint()
        ..color = FarmPalette.smoke.withValues(
          alpha: 0.55 * math.min(1, p * 6) * (1 - p),
        ),
    );
  }
}

void paintButterflies(Canvas canvas, double t, {required bool animate}) {
  const centers = [Offset(120, 440), Offset(300, 612)];
  for (var k = 0; k < centers.length; k++) {
    final u = animate ? t * 0.33 + k * 2 : k * 2.0;
    final at =
        centers[k] + Offset(math.sin(u) * 74, math.sin(u * 2.1 + 1) * 26);
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..scale(0.8);
    paintArt(
      canvas,
      artButterfly,
      ArtStyle(
        time: t,
        animate: animate,
        recolor: k == 0
            ? null
            : (c) => c == ForestPalette.butterflyOrange
                  ? ForestPalette.butterflyBlue
                  : c == ForestPalette.butterflyOrangeLight
                  ? ForestPalette.butterflyBlueLight
                  : c,
      ),
    );
    canvas.restore();
  }
}

void paintPops(Canvas canvas, List<FarmPop> pops, double t) {
  for (final pop in pops) {
    final p = (t - pop.start) / FarmPop.seconds;
    if (p < 0 || p >= 1) continue;
    final at = pop.at - Offset(0, 34 * Curves.easeOut.transform(p));
    final box = Rect.fromCenter(center: at, width: 80, height: 40);
    final fade = p < 0.6 ? 1.0 : (1 - p) / 0.4;
    canvas
      ..saveLayer(
        box,
        Paint()..color = FarmPalette.bubble.withValues(alpha: fade),
      )
      ..drawCircle(
        at - const Offset(17, 0),
        8,
        Paint()..color = FarmPalette.bubbleRing,
      )
      ..drawCircle(
        at - const Offset(17, 0),
        5,
        Paint()..color = FarmPalette.pollen,
      );
    pop.text.paint(canvas, at - Offset(4, pop.text.height / 2));
    canvas.restore();
  }
}

/// Toplanmayı bekleyen ürünün üstünde sallanan balon.
void paintBubbles(
  Canvas canvas,
  List<FarmBubble> bubbles,
  FarmSprites sprites,
  double t, {
  required bool animate,
}) {
  for (var k = 0; k < bubbles.length; k++) {
    final (:at, :icon, item: _) = bubbles[k];
    final lift = animate ? math.sin(t * 2.4 + k * 1.1) * 2.2 : 0.0;
    final c = at + Offset(0, lift);
    final fill = Paint()..color = FarmPalette.bubble;
    canvas
      ..drawPath(
        Path()..addPolygon([
          c + const Offset(0, 21),
          c + const Offset(-7, 11),
          c + const Offset(7, 11),
        ], true),
        fill,
      )
      ..drawCircle(c, 16, fill)
      ..drawCircle(
        c,
        16,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..color = FarmPalette.bubbleRing,
      );
    drawSprite(canvas, sprites.art(icon, 0.72), c, 0.72);
  }
}
