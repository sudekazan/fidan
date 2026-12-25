import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/motion.dart';
import '../../core/settings/settings.dart';
import '../forest/art/art.dart';
import '../forest/art/art_data.g.dart';
import '../forest/art/forest_palette.dart';
import 'art/farm_art.dart';
import 'art/farm_palette.dart';
import 'farm_animals.dart';
import 'farm_ground.dart';
import 'farm_layout.dart';
import 'farm_model.dart';
import 'farm_sprites.dart';

/// Kaydırılıp yakınlaştırılan canlı çiftlik.
class FarmScene extends ConsumerStatefulWidget {
  const FarmScene({super.key, required this.farm, this.night = false});

  final FarmState farm;

  /// Koyu temada sahne hafifçe koyulaşır.
  final bool night;

  @override
  ConsumerState<FarmScene> createState() => _FarmSceneState();
}

class _FarmSceneState extends ConsumerState<FarmScene>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final _clock = ValueNotifier<double>(0);
  final _view = TransformationController();
  Duration _last = Duration.zero;
  Size? _viewport;

  FarmSprites? _sprites;
  late ui.Picture _ground;
  late List<Wanderer> _cows;
  late List<Wanderer> _hens;

  /// Dokunulan hayvanın zıplamaya başladığı an.
  final _hops = <Wanderer, double>{};

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((elapsed) {
      final dt = (elapsed - _last).inMicroseconds / 1e6;
      _last = elapsed;
      _clock.value += dt;
    });
    _prepare();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Yakınlaştırınca da net kalsın diye ekranın 1,6 katı hazırlanır.
    final ratio = MediaQuery.devicePixelRatioOf(context) * 1.6;
    if (_sprites?.pixelRatio != ratio) {
      _sprites?.dispose();
      _sprites = FarmSprites(ratio);
    }
  }

  @override
  void didUpdateWidget(FarmScene old) {
    super.didUpdateWidget(old);
    if (old.farm != widget.farm) {
      _ground.dispose();
      _prepare();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _clock.dispose();
    _view.dispose();
    _ground.dispose();
    _sprites?.dispose();
    super.dispose();
  }

  void _prepare() {
    final farm = widget.farm;
    _hops.clear();
    _ground = recordGround(farm);
    _cows = [
      for (var k = 0; k < farm.cows; k++)
        Wanderer(
          index: k,
          count: farm.cows,
          pen: FarmLayout.cowPen,
          half: FarmLayout.cowPenHalf,
          period: 13 + k * 1.3,
          speed: 9,
          strideLength: 13,
          pecks: false,
        ),
    ];
    _hens = [
      for (var k = 0; k < farm.hens; k++)
        Wanderer(
          index: k,
          count: farm.hens,
          pen: FarmLayout.henPen,
          half: FarmLayout.henPenHalf,
          period: 6 + (k * 0.7) % 3,
          speed: 17,
          strideLength: 7,
          pecks: true,
          backMargin: 0.38,
        ),
    ];
  }

  void _syncTicker(bool animate) {
    if (animate && !_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    } else if (!animate && _ticker.isActive) {
      _ticker.stop();
    }
  }

  void _resetView(Size viewport) {
    _viewport = viewport;
    const world = FarmLayout.world;
    const frame = FarmLayout.frame;
    // Açılışta çiftliğin tamamı görünsün.
    final scale = FarmLayout.homeScale(viewport);
    // Bakış açılış bölümünün içinde kalır; ekran ondan genişse ortalanır.
    double start(double view, double from, double to, double home) {
      final size = view / scale;
      if (size >= to - from) return (from + to - size) / 2;
      return (home - size / 2).clamp(from, to - size);
    }

    final left = start(
      viewport.width,
      frame.left,
      frame.right,
      FarmLayout.home.dx,
    );
    final top = start(
      viewport.height,
      frame.top,
      frame.bottom,
      FarmLayout.home.dy,
    );
    final x = (world.left - left) * scale;
    final y = (world.top - top) * scale;
    _view.value = Matrix4.identity()
      ..translateByDouble(x, y, 0, 1)
      ..scaleByDouble(scale, scale, 1, 1);
  }

  void _onTap(Offset local, {required bool animate}) {
    final p = local + FarmLayout.world.topLeft;
    Wanderer? hit;
    var best = 26.0;
    for (final (list, lift) in [(_cows, 16.0), (_hens, 10.0)]) {
      for (final a in list) {
        final c = a.at(_clock.value).position - Offset(0, lift);
        final d = (c - p).distance;
        if (d < best) {
          best = d;
          hit = a;
        }
      }
    }
    if (hit == null) return;
    if (ref.read(settingsProvider).haptics) HapticFeedback.lightImpact();
    if (animate) _hops[hit] = _clock.value;
  }

  @override
  Widget build(BuildContext context) {
    final animate = !context.reduceMotion && ref.watch(motionAllowedProvider);
    _syncTicker(animate);
    return LayoutBuilder(
      builder: (context, constraints) {
        final viewport = constraints.biggest;
        if (_viewport != viewport) _resetView(viewport);
        final minScale = FarmLayout.minScale(viewport);
        return InteractiveViewer(
          transformationController: _view,
          constrained: false,
          minScale: minScale,
          maxScale: math.max(2.6, minScale * 2),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: (d) => _onTap(d.localPosition, animate: animate),
            child: RepaintBoundary(
              child: CustomPaint(
                size: FarmLayout.world.size,
                isComplex: true,
                willChange: animate,
                painter: _FarmPainter(
                  farm: widget.farm,
                  sprites: _sprites!,
                  ground: _ground,
                  cows: _cows,
                  hens: _hens,
                  hops: _hops,
                  clock: _clock,
                  view: _view,
                  viewport: viewport,
                  animate: animate,
                  night: widget.night,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

const _treeScale = 0.56;
const _cowScale = 0.62;
const _henScale = 0.72;

/// Orman kenarı ve çayırdaki ağaçlar: tür, yer, ölçek.
const _wildTrees = [
  ('cam', Offset(-120, 104), 0.6),
  ('mese', Offset(-66, 98), 0.56),
  ('cam', Offset(-14, 92), 0.6),
  ('sedir', Offset(40, 90), 0.56),
  ('ihlamur', Offset(98, 88), 0.54),
  ('cam', Offset(152, 84), 0.58),
  ('mese', Offset(206, 84), 0.55),
  ('cam', Offset(258, 82), 0.56),
  ('cinar', Offset(312, 86), 0.56),
  ('sedir', Offset(366, 90), 0.58),
  ('cam', Offset(420, 94), 0.6),
  ('ihlamur', Offset(474, 100), 0.56),
  ('cam', Offset(524, 108), 0.6),
  ('sedir', Offset(-142, 168), 0.58),
  ('ihlamur', Offset(-92, 158), 0.52),
  ('cam', Offset(-44, 154), 0.6),
  ('mese', Offset(10, 146), 0.56),
  ('sedir', Offset(140, 130), 0.52),
  ('cam', Offset(186, 128), 0.54),
  ('cinar', Offset(232, 132), 0.54),
  ('mese', Offset(336, 138), 0.56),
  ('cam', Offset(384, 146), 0.6),
  ('sedir', Offset(436, 156), 0.6),
  ('cam', Offset(488, 168), 0.62),
  ('mese', Offset(530, 190), 0.58),
  ('cam', Offset(-128, 240), 0.56),
  ('ihlamur', Offset(-96, 706), 0.6),
  ('cam', Offset(-134, 660), 0.54),
  ('mese', Offset(-40, 716), 0.56),
  ('cinar', Offset(330, 700), 0.58),
  ('cam', Offset(400, 672), 0.52),
  ('mese', Offset(452, 720), 0.6),
  ('cam', Offset(506, 700), 0.58),
  ('ihlamur', Offset(508, 420), 0.56),
  ('cam', Offset(500, 250), 0.56),
];

/// Çiftliğin dışındaki ağaçlar: üstte derin orman, yanlarda seyrek, altta
/// karşı kıyı. Yerleri sabit tohumdan gelir, her açılışta aynıdır.
final List<(String, Offset, double)> _edgeTrees = () {
  const species = ['cam', 'mese', 'sedir', 'cam', 'ihlamur', 'cinar'];
  final r = math.Random(11);
  final trees = <(String, Offset, double)>[];
  void add(double x, double y, double jitter) => trees.add((
    species[r.nextInt(species.length)],
    Offset(
      x + (r.nextDouble() - 0.5) * jitter,
      y + (r.nextDouble() - 0.5) * jitter * 0.5,
    ),
    0.54 + r.nextDouble() * 0.1,
  ));
  const world = FarmLayout.world;
  for (var row = 0; row < 4; row++) {
    for (var x = world.left + (row.isOdd ? 28 : 0); x <= world.right; x += 56) {
      add(x, -96 + row * 46, 18);
    }
  }
  for (final y in [100.0, 160.0]) {
    for (final x in [-236.0, -190.0, 584.0, 632.0]) {
      add(x, y, 16);
    }
  }
  for (var y = 250.0; y < 720; y += 92) {
    add(-214, y, 60);
    // Sağda dere daha yukarıdan geçer.
    if (y < 650) add(604, y + 40, 60);
  }
  for (var x = world.left + 20; x <= world.right; x += 74) {
    add(x, 1046, 34);
    add(x + 36, 1108, 30);
  }
  return trees;
}();

typedef _Item = (double depth, void Function(Canvas canvas, double t) paint);

class _FarmPainter extends CustomPainter {
  _FarmPainter({
    required this.farm,
    required this.sprites,
    required this.ground,
    required this.cows,
    required this.hens,
    required this.hops,
    required this.clock,
    required this.view,
    required this.viewport,
    required this.animate,
    required this.night,
  }) : super(repaint: clock) {
    _still = _stillItems();
  }

  final FarmState farm;
  final FarmSprites sprites;
  final ui.Picture ground;
  final List<Wanderer> cows;
  final List<Wanderer> hens;
  final Map<Wanderer, double> hops;
  final ValueNotifier<double> clock;
  final TransformationController view;
  final Size viewport;
  final bool animate;
  final bool night;

  /// Yeri değişmeyen nesneler; her karede hayvanlarla birlikte sıralanır.
  late final List<_Item> _still;

  static final _imagePaint = Paint()..filterQuality = FilterQuality.medium;

  /// Ekranda görünen bölüm; dışındaki ağaçlar çizilmez. Sahne dururken
  /// kaydırma yeniden çizmediği için o zaman dünyanın tamamıdır.
  var _visible = FarmLayout.world;

  Rect _visibleWorld() {
    if (!animate) return FarmLayout.world.inflate(200);
    final scale = view.value.getMaxScaleOnAxis();
    final shift = view.value.getTranslation();
    final at = Offset(-shift.x, -shift.y) / scale + FarmLayout.world.topLeft;
    // Ağaç, dibinden yukarı ve yanlara taşar.
    final r = (at & viewport / scale).inflate(70);
    return Rect.fromLTRB(r.left, r.top, r.right, r.bottom + 90);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final t = clock.value;
    const world = FarmLayout.world;
    _visible = _visibleWorld();
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..translate(-world.left, -world.top)
      ..drawPicture(ground);
    _paintShimmer(canvas, t);

    final items = [..._still];
    for (var k = 0; k < cows.length; k++) {
      final pose = cows[k].at(t);
      final hop = _hop(cows[k], t);
      items.add((pose.position.dy, (c, t) => _paintCow(c, pose, k, hop, t)));
    }
    for (var k = 0; k < hens.length; k++) {
      final pose = hens[k].at(t);
      final hop = _hop(hens[k], t);
      items.add((pose.position.dy, (c, t) => _paintHen(c, pose, k, hop)));
    }
    items.sort((a, b) => a.$1.compareTo(b.$1));
    for (final i in items) {
      i.$2(canvas, t);
    }

    _paintSmoke(canvas, t);
    if (!night) _paintButterflies(canvas, t);
    _paintBubbles(canvas, t);
    if (night) {
      canvas.drawRect(
        world,
        Paint()..color = ForestPalette.night.withValues(alpha: 0.15),
      );
    }
    canvas.restore();
  }

  List<_Item> _stillItems() {
    _Item building(FarmArt art, Offset at, double scale) =>
        (at.dy, (c, _) => _sprite(c, sprites.art(art, 1), at, scale));
    final barnScale = 0.86 + 0.11 * (farm.barnTier - 1);
    final coopScale = 0.8 + 0.12 * (farm.coopTier - 1);
    return [
      for (final (species, at, scale) in [..._wildTrees, ..._edgeTrees])
        (at.dy, (c, t) => _paintTree(c, species, at, scale, t)),
      for (var k = 0; k < farm.trees.length; k++)
        (
          FarmLayout.tree(k).dy,
          (c, t) =>
              _paintTree(c, farm.trees[k], FarmLayout.tree(k), _treeScale, t),
        ),
      building(FarmArt.house, FarmLayout.house, 0.92),
      building(FarmArt.board, FarmLayout.board, 0.95),
      if (farm.barnTier > 0) ...[
        building(FarmArt.silo, FarmLayout.silo, 0.85),
        building(FarmArt.barn, FarmLayout.barn, barnScale),
        building(FarmArt.bale, FarmLayout.bale, 0.8),
        ..._fence(FarmLayout.cowPen, FarmLayout.cowPenHalf),
      ],
      if (farm.coopTier > 0) ...[
        building(FarmArt.coop, FarmLayout.coop, coopScale),
        ..._fence(FarmLayout.henPen, FarmLayout.henPenHalf),
      ],
      for (var k = 0; k < farm.fields.length; k++)
        (
          FarmLayout.field(k).dy,
          (c, t) => _paintCrop(c, farm.fields[k], FarmLayout.field(k), t),
        ),
    ];
  }

  List<_Item> _fence(Offset c, Size half) => [
    (
      c.dy - half.height,
      (canvas, _) => paintFence(canvas, c, half, front: false),
    ),
    (
      c.dy + half.height,
      (canvas, _) => paintFence(canvas, c, half, front: true),
    ),
  ];

  void _sprite(Canvas canvas, FarmSprite s, Offset at, double scale) =>
      canvas.drawImageRect(
        s.image,
        s.source,
        Rect.fromLTRB(
          at.dx + s.box.left * scale,
          at.dy + s.box.top * scale,
          at.dx + s.box.right * scale,
          at.dy + s.box.bottom * scale,
        ),
        _imagePaint,
      );

  /// Rüzgâr soldan sağa dalga gibi geçer.
  double _wind(double x, double t) => animate
      ? gustDegrees(t - (x - FarmLayout.world.left) / 700 * 1.2) * math.pi / 180
      : 0;

  void _paintTree(
    Canvas canvas,
    String species,
    Offset at,
    double scale,
    double t,
  ) {
    if (!_visible.contains(at)) return;
    final sway = animate ? math.sin(t * 1.1 + at.dx * 0.7) * 0.008 : 0.0;
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..rotate(_wind(at.dx, t) * 0.6 + sway);
    _sprite(canvas, sprites.tree(species, _treeScale), Offset.zero, scale);
    canvas.restore();
  }

  /// Bir tarlanın bütün bitkileri tek çağrıda basılır.
  void _paintCrop(Canvas canvas, FarmField field, Offset center, double t) {
    final g = field.growth.clamp(0.0, 1.0);
    final (art, base, cols, rows) = switch (field.crop) {
      Crop.wheat when g < 0.25 => (FarmArt.wheatSprout, 0.8, 4, 4),
      Crop.wheat when g < 1 => (FarmArt.wheatGreen, 0.36 + 0.24 * g, 4, 4),
      Crop.wheat => (FarmArt.wheatRipe, 0.56, 4, 4),
      Crop.sunflower => (FarmArt.sunflower, 0.26 + 0.36 * g, 4, 3),
      Crop.grape => (FarmArt.vine, 0.28 + 0.3 * g, 3, 3),
    };
    final sprite = sprites.art(art, 0.6);
    final anchor = Offset(-sprite.box.left, -sprite.box.top);
    final pixels = sprite.image.width / sprite.box.width;
    const half = FarmLayout.fieldHalf;
    final spots = [
      for (var j = 0; j < rows; j++)
        for (var i = 0; i < cols; i++)
          FarmLayout.inDiamond(
            center,
            half * 0.9,
            (i + 0.5) / cols,
            (j + 0.5) / rows,
          ),
    ]..sort((a, b) => a.dy.compareTo(b.dy));
    final transforms = Float32List(spots.length * 4);
    final rects = Float32List(spots.length * 4);
    for (var k = 0; k < spots.length; k++) {
      final s = spots[k];
      final bend = animate
          ? _wind(s.dx, t) * 1.3 +
                math.sin(t * 1.7 - s.dx * 0.06 + s.dy * 0.04) * 0.045
          : 0.0;
      final scale = base / pixels;
      final cos = math.cos(bend) * scale, sin = math.sin(bend) * scale;
      final ax = anchor.dx * pixels, ay = anchor.dy * pixels;
      transforms
        ..[k * 4] = cos
        ..[k * 4 + 1] = sin
        ..[k * 4 + 2] = s.dx - cos * ax + sin * ay
        ..[k * 4 + 3] = s.dy - sin * ax - cos * ay;
      rects
        ..[k * 4 + 2] = sprite.source.right
        ..[k * 4 + 3] = sprite.source.bottom;
    }
    canvas.drawRawAtlas(
      sprite.image,
      transforms,
      rects,
      null,
      null,
      null,
      _imagePaint,
    );
  }

  double _hop(Wanderer a, double t) {
    final start = hops[a];
    if (start == null) return 0;
    final p = (t - start) / 0.7;
    if (p < 0 || p >= 1) return 0;
    // İki küçük zıplama.
    return math.sin((p * 2 % 1) * math.pi) * (p < 0.5 ? 1 : 0.5);
  }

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
      _sprite(canvas, sprite, at, 1);
      return;
    }
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..rotate(angle);
    _sprite(canvas, sprite, Offset.zero, 1);
    canvas.restore();
  }

  void _paintCow(Canvas canvas, AnimalPose p, int k, double hop, double t) {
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

  void _paintHen(Canvas canvas, AnimalPose p, int k, double hop) {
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

  void _paintShimmer(Canvas canvas, double t) {
    const lines = [
      (Offset(40, 812), 26.0),
      (Offset(150, 828), 34.0),
      (Offset(280, 850), 30.0),
      (Offset(-80, 822), 28.0),
      (Offset(400, 838), 32.0),
      (Offset(480, 876), 26.0),
      (Offset(90, 880), 30.0),
      (Offset(-30, 896), 24.0),
      (Offset(330, 902), 34.0),
      (Offset(-220, 838), 30.0),
      (Offset(-170, 900), 26.0),
      (Offset(560, 820), 30.0),
      (Offset(590, 890), 26.0),
      (Offset(200, 928), 28.0),
    ];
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

  void _paintSmoke(Canvas canvas, double t) {
    if (!animate) return;
    for (var k = 0; k < 3; k++) {
      final p = (t / 4.5 + k / 3) % 1;
      canvas.drawCircle(
        FarmLayout.chimney +
            Offset(math.sin(p * 4 + k) * 5 + p * 12, -4 - p * 42),
        3.5 + p * 7,
        Paint()
          ..color = FarmPalette.smoke.withValues(
            alpha: 0.55 * math.min(1, p * 6) * (1 - p),
          ),
      );
    }
  }

  void _paintButterflies(Canvas canvas, double t) {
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

  /// Toplanmayı bekleyen ürünün üstünde sallanan balon.
  void _paintBubbles(Canvas canvas, double t) {
    final bubbles = [
      // Aynı ekinden kaç tarla hazır olursa olsun tek balon yeter.
      for (final crop in Crop.values)
        if (farm.fields.indexWhere((f) => f.ready && f.crop == crop)
            case final k when k >= 0)
          (
            FarmLayout.field(k) - const Offset(0, 48),
            switch (crop) {
              Crop.wheat => FarmArt.iconWheat,
              Crop.sunflower => FarmArt.iconSunflower,
              Crop.grape => FarmArt.iconGrapes,
            },
          ),
      if (farm.milkReady)
        (FarmLayout.cowPen - const Offset(0, 76), FarmArt.iconMilk),
      if (farm.eggsReady)
        (FarmLayout.henPen - const Offset(34, 62), FarmArt.iconEgg),
    ];
    for (var k = 0; k < bubbles.length; k++) {
      final (at, icon) = bubbles[k];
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
      _sprite(canvas, sprites.art(icon, 0.72), c, 0.72);
    }
  }

  @override
  bool shouldRepaint(_FarmPainter old) =>
      old.farm != farm ||
      old.sprites != sprites ||
      old.ground != ground ||
      old.viewport != viewport ||
      old.animate != animate ||
      old.night != night;
}
