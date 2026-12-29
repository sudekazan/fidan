import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'art/farm_art.dart';
import 'art/farm_palette.dart';
import 'farm_animals.dart';
import 'farm_sprites.dart';

const _cowScale = 0.62;
const _henScale = 0.72;

/// İnek ve tavuğu parçalarından çizer: bacak, kuyruk ve baş ayrı oynar.
class FarmAnimalPainter {
  const FarmAnimalPainter(this.sprites, {required this.animate});

  final FarmSprites sprites;
  final bool animate;

  void _shadow(Canvas canvas, double rx, double ry) => canvas.drawOval(
    Rect.fromCenter(center: const Offset(0, 1), width: rx * 2, height: ry * 2),
    Paint()..color = FarmPalette.shadow.withValues(alpha: 0.16),
  );

  void _part(
    Canvas canvas,
    FarmArt art,
    double scale, {
    Offset at = Offset.zero,
    double angle = 0,
  }) {
    final sprite = sprites.art(art, scale);
    if (angle == 0) {
      drawSprite(canvas, sprite, at, 1);
      return;
    }
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..rotate(angle);
    drawSprite(canvas, sprite, Offset.zero, 1);
    canvas.restore();
  }

  /// [k] sürüdeki sırası; kuyruk ve soluk aynı anda oynamasın.
  void cow(Canvas canvas, AnimalPose p, int k, double hop, double t) {
    canvas
      ..save()
      ..translate(p.position.dx, p.position.dy)
      ..scale(p.facingRight ? -_cowScale : _cowScale, _cowScale);
    _shadow(canvas, 30, 5);
    canvas.translate(0, -9 * hop);
    final swing = p.walking ? math.sin(p.stride) * 0.32 : 0.0;
    final bob = p.walking ? -math.sin(p.stride).abs() * 1.4 : 0.0;
    final tail = animate
        ? math.sin(t * 2.3 + k * 1.9) *
              (0.12 + 0.2 * math.max(0, math.sin(t * 0.5 + k)))
        : 0.0;
    _part(
      canvas,
      FarmArt.cowTail,
      _cowScale,
      at: Offset(27, -32 + bob),
      angle: tail,
    );
    for (final (x, dir) in const [(-15.0, 1.0), (22.0, -1.0)]) {
      _part(
        canvas,
        FarmArt.cowLegFar,
        _cowScale,
        at: Offset(x, -14),
        angle: swing * dir,
      );
    }
    for (final (x, dir) in const [(-7.0, -1.0), (14.0, 1.0)]) {
      _part(
        canvas,
        FarmArt.cowLegNear,
        _cowScale,
        at: Offset(x, -14),
        angle: swing * dir,
      );
    }
    _part(canvas, FarmArt.cowBody, _cowScale, at: Offset(0, bob));
    final breath = animate ? math.sin(t * 1.6 + k) * 0.5 : 0.0;
    _part(
      canvas,
      FarmArt.cowHead,
      _cowScale,
      at: Offset(-2 * p.headDown, bob * 1.4 + breath + 17 * p.headDown),
    );
    canvas.restore();
  }

  /// [k] kümesteki sırası; her üçüncüsü kahverengidir.
  void hen(Canvas canvas, AnimalPose p, int k, double hop) {
    canvas
      ..save()
      ..translate(p.position.dx, p.position.dy)
      ..scale(p.facingRight ? -_henScale : _henScale, _henScale);
    _shadow(canvas, 11, 2.6);
    canvas.translate(0, -12 * hop);
    final swing = p.walking ? math.sin(p.stride) * 0.55 : 0.0;
    _part(
      canvas,
      FarmArt.henLeg,
      _henScale,
      at: const Offset(-2, -6),
      angle: swing,
    );
    _part(
      canvas,
      FarmArt.henLeg,
      _henScale,
      at: const Offset(4, -6),
      angle: -swing,
    );
    final bob = p.walking ? -math.sin(p.stride).abs() * 1.2 : 0.0;
    canvas
      ..translate(0, -6 + bob)
      ..rotate(-0.85 * p.headDown + (p.walking ? swing * 0.08 : 0));
    _part(
      canvas,
      k % 3 == 1 ? FarmArt.henBrown : FarmArt.henWhite,
      _henScale,
      at: const Offset(0, 6),
    );
    canvas.restore();
  }
}
