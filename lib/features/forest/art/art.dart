import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// EK B'deki animasyon sınıfları.
enum ArtAnim { sw, bob, tw, fall, flap, buzz, hover }

sealed class ArtNode {
  const ArtNode();
  Rect get bounds;
}

/// Tek bir şekil (SVG'deki circle, ellipse, rect, path).
class ArtShape extends ArtNode {
  ArtShape({
    required this.path,
    this.fill,
    this.fillOpacity = 1,
    this.stroke,
    this.strokeWidth = 1,
    this.strokeOpacity = 1,
    this.roundCap = false,
  });

  final Path path;
  final Color? fill;
  final double fillOpacity;
  final Color? stroke;
  final double strokeWidth;
  final double strokeOpacity;
  final bool roundCap;

  @override
  late final Rect bounds = path.getBounds();
}

/// Grup: dönüşüm ve isteğe bağlı animasyon.
class ArtGroup extends ArtNode {
  ArtGroup({
    required this.children,
    this.anim,
    this.delay = 0,
    this.duration,
    this.scale = 1,
    this.rotate = 0,
    this.dx = 0,
    this.dy = 0,
  });

  final List<ArtNode> children;
  final ArtAnim? anim;

  /// CSS animation-delay (sn). Negatif gecikme döngüyü ileri alır.
  final double delay;

  /// CSS animation-duration (sn); boşsa animasyonun kendi süresi.
  final double? duration;
  final double scale;
  final double rotate;
  final double dx;
  final double dy;

  @override
  late final Rect bounds = children
      .map((c) => c.bounds)
      .fold<Rect?>(null, (a, b) => a == null ? b : a.expandToInclude(b))!;
}

/// Çizim ayarları: zaman, renk değişimi (kuru ağaç), animasyon kapalı mı.
class ArtStyle {
  const ArtStyle({
    this.time = 0,
    this.delayOffset = 0,
    this.recolor,
    this.animate = true,
    this.opacity = 1,
  });

  /// Saniye cinsinden saat (tek Ticker'dan gelir).
  final double time;

  /// Ormandaki her ağaç için farklı başlangıç (robotik hareket olmasın).
  final double delayOffset;
  final Color Function(Color)? recolor;

  /// Hareketi azalt açıksa false: düşen parçacıklar gizlenir, şekiller durur.
  final bool animate;
  final double opacity;
}

double _ease(double t) => Curves.easeInOut.transform(t);

/// İleri-geri (alternate) döngü: 0→1→0.
double _pingPong(double t, double period) {
  final p = (t / period) % 2;
  return p <= 1 ? p : 2 - p;
}

void paintArt(Canvas canvas, ArtNode node, ArtStyle style) {
  switch (node) {
    case ArtShape():
      _paintShape(canvas, node, style);
    case ArtGroup():
      _paintGroup(canvas, node, style);
  }
}

void _paintShape(Canvas canvas, ArtShape s, ArtStyle style) {
  Color c(Color base, double o) {
    final col = style.recolor?.call(base) ?? base;
    return col.withValues(alpha: col.a * o * style.opacity);
  }

  if (s.fill != null) {
    canvas.drawPath(s.path, Paint()..color = c(s.fill!, s.fillOpacity));
  }
  if (s.stroke != null) {
    canvas.drawPath(
      s.path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s.strokeWidth
        ..strokeCap = s.roundCap ? StrokeCap.round : StrokeCap.butt
        ..color = c(s.stroke!, s.strokeOpacity),
    );
  }
}

void _paintGroup(Canvas canvas, ArtGroup g, ArtStyle style) {
  final anim = g.anim;
  if (anim == ArtAnim.fall && !style.animate) return;

  canvas.save();
  if (g.dx != 0 || g.dy != 0) canvas.translate(g.dx, g.dy);
  if (g.scale != 1) canvas.scale(g.scale);
  if (g.rotate != 0) canvas.rotate(g.rotate * math.pi / 180);

  var child = style;
  if (anim != null && style.animate) {
    final t = style.time - g.delay + style.delayOffset;
    final b = g.bounds;
    switch (anim) {
      case ArtAnim.sw:
        final v = _ease(_pingPong(t, g.duration ?? 4.2));
        _rotateAround(canvas, Offset(b.center.dx, b.bottom), -2.2 + 4.4 * v);
      case ArtAnim.bob:
        final v = _ease(_pingPong(t, g.duration ?? 2.7));
        canvas.translate(0.8 * v, -1.8 * v);
      case ArtAnim.hover:
        final v = _ease(_pingPong(t, g.duration ?? 0.7));
        canvas.translate(0, -4 * v);
      case ArtAnim.tw:
        final period = g.duration ?? 3.2;
        final p = (t / period) % 1;
        final v = _ease(p < 0.5 ? p * 2 : (1 - p) * 2);
        child = _withOpacity(style, 1 - 0.45 * v);
      case ArtAnim.flap:
        final v = _ease(_pingPong(t, g.duration ?? 0.2));
        _scaleAround(canvas, b.center, 1 - 0.8 * v, 1);
      case ArtAnim.buzz:
        final v = _pingPong(t, g.duration ?? 0.06);
        _scaleAround(canvas, Offset(b.center.dx, b.bottom), 1, 1 - 0.75 * v);
      case ArtAnim.fall:
        final p = (t / (g.duration ?? 7)) % 1;
        final c = b.center;
        canvas.translate(18 * p, 58 * p);
        _rotateAround(canvas, c, 240 * p);
        child = _withOpacity(style, p < 0.75 ? 1 : 1 - (p - 0.75) / 0.25);
    }
  }
  for (final c in g.children) {
    paintArt(canvas, c, child);
  }
  canvas.restore();
}

ArtStyle _withOpacity(ArtStyle s, double o) => ArtStyle(
  time: s.time,
  delayOffset: s.delayOffset,
  recolor: s.recolor,
  animate: s.animate,
  opacity: s.opacity * o,
);

void _rotateAround(Canvas canvas, Offset o, double degrees) {
  canvas.translate(o.dx, o.dy);
  canvas.rotate(degrees * math.pi / 180);
  canvas.translate(-o.dx, -o.dy);
}

void _scaleAround(Canvas canvas, Offset o, double sx, double sy) {
  canvas.translate(o.dx, o.dy);
  canvas.scale(sx, sy);
  canvas.translate(-o.dx, -o.dy);
}

/// Rüzgâr esintisi (gust): 7 sn döngü; %58'e kadar −1,5°, %66 +6°,
/// %74 −3°, %82 +2°, %90'dan sonra −1,5°. Ağacın dibinden döner.
double gustDegrees(double t) {
  final p = (t / 7) % 1;
  const keys = [
    (0.0, -1.5),
    (0.58, -1.5),
    (0.66, 6.0),
    (0.74, -3.0),
    (0.82, 2.0),
    (0.90, -1.5),
    (1.0, -1.5),
  ];
  for (var i = 0; i < keys.length - 1; i++) {
    final (a, va) = keys[i];
    final (b, vb) = keys[i + 1];
    if (p <= b) {
      final k = b == a ? 0.0 : _ease((p - a) / (b - a));
      return va + (vb - va) * k;
    }
  }
  return -1.5;
}
