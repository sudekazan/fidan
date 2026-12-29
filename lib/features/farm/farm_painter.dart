import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../core/rules/farm_rules.dart';
import 'art/farm_art.dart';
import 'farm_animal_painter.dart';
import 'farm_animals.dart';
import 'farm_effects.dart';
import 'farm_ground.dart';
import 'farm_layout.dart';
import 'farm_model.dart';
import 'farm_motion.dart';
import 'farm_placement.dart';
import 'farm_sprites.dart';
import 'farm_tool.dart';

const _treeScale = 0.56;

typedef _Item = (double depth, void Function(Canvas canvas, double t) paint);

/// Haritayı arkadan öne çizer: zemin, sıralanan nesneler, sonra efektler.
class FarmPainter extends CustomPainter {
  FarmPainter({
    required this.farm,
    required this.items,
    required this.draft,
    required this.draftFits,
    required this.sprites,
    required this.terrain,
    required this.layer,
    required this.signs,
    required this.cows,
    required this.hens,
    required this.hops,
    required this.clock,
    required this.view,
    required this.viewport,
    required this.animate,
    required this.night,
    required this.calm,
    required this.editing,
    required this.tool,
    required this.hand,
    required this.pops,
  }) : _bubbles = editing || calm || tool != null ? const [] : bubblesOf(farm),
       super(repaint: Listenable.merge([clock, hand])) {
    _still = [
      for (final i in items)
        if (i.id != draft?.id) ..._parts(i),
      ..._borders(),
    ];
    _lifted = draft == null ? const [] : _parts(draft!);
  }

  final FarmState farm;
  final List<FarmItem> items;
  final FarmItem? draft;
  final bool draftFits;
  final FarmSprites sprites;
  final ui.Picture terrain;
  final ui.Picture layer;
  final ui.Picture signs;
  final List<Wanderer> cows;
  final List<Wanderer> hens;
  final Map<Wanderer, double> hops;
  final ValueNotifier<double> clock;
  final TransformationController view;
  final Size viewport;
  final FarmTool? tool;
  final ValueNotifier<Offset?> hand;
  final List<FarmPop> pops;
  final List<FarmBubble> _bubbles;
  final bool animate;
  final bool night;
  final bool calm;
  final bool editing;

  late final _animals = FarmAnimalPainter(sprites, animate: animate);

  /// Yeri değişmeyen nesneler; her karede hayvanlarla birlikte sıralanır.
  late final List<_Item> _still;

  /// Taşınan nesne; hepsinin üstünde, hafif havada çizilir.
  late final List<_Item> _lifted;

  /// Ekranda görünen bölüm; dışındaki ağaçlar çizilmez. Sahne dururken
  /// kaydırma yeniden çizmediği için o zaman dünyanın tamamıdır.
  var _visible = FarmLayout.world;

  Rect _visibleWorld() {
    if (!animate) return FarmLayout.world.inflate(200);
    // getMaxScaleOnAxis 1'in altını göstermez (z ekseni hep 1).
    final scale = view.value.entry(0, 0);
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
      ..drawPicture(terrain);
    paintShimmer(canvas, t, animate: animate);
    canvas.drawPicture(layer);

    _paintSorted(canvas, [
      ..._still,
      if (draft?.thing != FarmThing.cowPen) ..._cowItems(t),
      if (draft?.thing != FarmThing.henPen) ..._henItems(t),
    ], t);
    if (items.where((i) => i.thing == FarmThing.house).firstOrNull
        case final house? when animate) {
      paintSmoke(canvas, FarmLayout.center(house) - const Offset(11, 117), t);
    }
    canvas.drawPicture(signs);
    if (night) {
      paintNight(canvas, items);
      paintFireflies(canvas, t, animate: animate);
    } else {
      paintButterflies(canvas, t, animate: animate);
    }
    // Balon ve coin gecede de parlak kalır.
    paintBubbles(canvas, _bubbles, sprites, t, animate: animate);
    paintPops(canvas, pops, t);
    if ((tool, hand.value) case (final tool?, final at?)) {
      // Parmağın altında kalmasın diye biraz yukarıda durur.
      drawSprite(
        canvas,
        sprites.art(tool.icon, 1.3),
        at - const Offset(0, 26),
        1.3,
      );
    }
    if (draft != null) _paintDraft(canvas, t);
    canvas.restore();
  }

  void _paintSorted(Canvas canvas, List<_Item> items, double t) {
    items.sort((a, b) => a.$1.compareTo(b.$1));
    for (final i in items) {
      i.$2(canvas, t);
    }
  }

  void _paintDraft(Canvas canvas, double t) {
    final item = draft!;
    final ground = FarmGround(canvas)..spot(item, fits: draftFits);
    canvas
      ..save()
      ..translate(0, -8);
    ground.item(item);
    _paintSorted(canvas, [
      ..._lifted,
      if (item.thing == FarmThing.cowPen) ..._cowItems(t),
      if (item.thing == FarmThing.henPen) ..._henItems(t),
    ], t);
    canvas.restore();
  }

  List<_Item> _cowItems(double t) => [
    for (final (k, cow) in cows.indexed)
      if (cow.at(t) case final pose)
        (pose.position.dy, (c, t) => _animals.cow(c, pose, k, _hop(cow, t), t)),
  ];

  List<_Item> _henItems(double t) => [
    for (final (k, hen) in hens.indexed)
      if (hen.at(t) case final pose)
        (pose.position.dy, (c, t) => _animals.hen(c, pose, k, _hop(hen, t))),
  ];

  /// Kullanıcının arazisini çeviren çitler. İki yanı da onunsa çit kalkar.
  List<_Item> _borders() {
    final owned = farm.parcels;
    final edges = [
      for (final e in FarmLayout.borders)
        if (owned.contains(e.$3) != owned.contains(e.$4)) e,
    ];
    final starts = {for (final e in edges) e.$1};
    return [
      for (final (a, b, _, _) in edges)
        (
          (a.dy + b.dy) / 2,
          (c, _) {
            if (!_visible.contains(a)) return;
            paintParcelFence(c, a, b, endPost: !starts.contains(b));
          },
        ),
    ];
  }

  /// Nesnenin çizilecek parçaları, arkadan öne sıralanacak derinlikleriyle.
  List<_Item> _parts(FarmItem item) {
    final at = FarmLayout.center(item);
    _Item art(FarmArt art, {Offset shift = Offset.zero, double scale = 1}) => (
      (at + shift).dy,
      (c, _) {
        if (!item.flipped) {
          drawSprite(c, sprites.art(art, 1), at + shift, scale);
          return;
        }
        c
          ..save()
          ..translate(at.dx + shift.dx, at.dy + shift.dy)
          ..scale(-1, 1);
        drawSprite(c, sprites.art(art, 1), Offset.zero, scale);
        c.restore();
      },
    );
    return switch (item.thing) {
      FarmThing.field => [
        if (item.crop != null) (at.dy, (c, t) => _paintCrop(c, item, at, t)),
      ],
      FarmThing.cowPen => _fence(at, FarmLayout.halfOf(item.thing)),
      FarmThing.henPen => [
        ..._fence(at, FarmLayout.halfOf(item.thing)),
        art(
          FarmArt.coop,
          shift: FarmLayout.coopShift,
          scale: 0.8 + 0.12 * (farm.coopTier - 1),
        ),
      ],
      FarmThing.barn => [
        art(FarmArt.silo, shift: FarmLayout.siloShift, scale: 0.85),
        art(
          FarmArt.barn,
          shift: FarmLayout.barnShift,
          scale: 0.86 + 0.11 * (farm.barnTier - 1),
        ),
      ],
      FarmThing.house => [art(FarmArt.house, scale: houseScale)],
      FarmThing.board => [
        art(FarmArt.board, shift: const Offset(0, 4), scale: 0.95),
      ],
      FarmThing.bale => [
        art(FarmArt.bale, shift: const Offset(0, 6), scale: 0.8),
      ],
      FarmThing.tree => [
        if (treeSpot(item) case final spot)
          (
            spot.dy,
            (c, t) => _paintTree(
              c,
              item.species!,
              spot,
              _treeScale * _ripe(item, spot, t),
              t,
            ),
          ),
      ],
      // Taş yolun üstünden geçilir; her şeyin altında kalır.
      FarmThing.path => [
        if (art(FarmArt.path) case (_, final paint)) (-1e9, paint),
      ],
      FarmThing.fence => [art(FarmArt.fence)],
      FarmThing.flowerBed => [art(FarmArt.flowerBed, scale: 0.92)],
      FarmThing.bench => [art(FarmArt.bench, scale: 0.86)],
      FarmThing.lantern => [art(FarmArt.lantern, shift: const Offset(0, 3))],
      FarmThing.scarecrow => [
        art(FarmArt.scarecrow, shift: const Offset(0, 3), scale: 0.95),
      ],
      FarmThing.well => [art(FarmArt.well, scale: 0.92)],
      FarmThing.fountain => [
        art(FarmArt.fountain),
        (at.dy + 0.1, (c, t) => _paintJets(c, at, t)),
      ],
      FarmThing.windmill => [
        art(FarmArt.windmill),
        (at.dy + 0.1, (c, t) => _paintSail(c, at, t)),
      ],
    };
  }

  /// Çeşmenin suyu hafifçe yükselip alçalır.
  void _paintJets(Canvas canvas, Offset at, double t) {
    final lift = animate ? 1 + 0.05 * math.sin(t * 5) : 1.0;
    canvas
      ..save()
      ..translate(at.dx, at.dy - 8)
      ..scale(1, lift)
      ..translate(0, 8);
    drawSprite(canvas, sprites.art(FarmArt.fountainJets, 1), Offset.zero, 1);
    canvas.restore();
  }

  /// Yel değirmeninin kanatları.
  void _paintSail(Canvas canvas, Offset at, double t) {
    canvas
      ..save()
      ..translate(at.dx, at.dy - 68)
      ..rotate(0.38 + (animate ? t * 0.55 : 0));
    drawSprite(canvas, sprites.art(FarmArt.windmillSail, 1), Offset.zero, 1);
    canvas.restore();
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

  double _wind(double x, double t) => animate ? windAngle(x, t) : 0;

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
    drawSprite(canvas, sprites.tree(species, _treeScale), Offset.zero, scale);
    canvas.restore();
  }

  /// Hazır tarla ve ağacın boyu; komşular aynı anda kıpırdamaz.
  double _ripe(FarmItem item, Offset at, double t) =>
      animate && !editing && !calm && item.ready
      ? ripePulse(t + at.dx * 0.013 + at.dy * 0.007)
      : 1;

  /// Bir tarlanın bütün bitkileri tek çağrıda basılır.
  void _paintCrop(Canvas canvas, FarmItem field, Offset center, double t) {
    final g = field.growth.clamp(0.0, 1.0);
    final (art, base, cols, rows) = switch (field.crop!) {
      Crop.wheat when g < 0.25 => (FarmArt.wheatSprout, 0.8, 4, 4),
      Crop.wheat when g < 1 => (FarmArt.wheatGreen, 0.36 + 0.24 * g, 4, 4),
      Crop.wheat => (FarmArt.wheatRipe, 0.56, 4, 4),
      Crop.sunflower => (FarmArt.sunflower, 0.26 + 0.36 * g, 4, 3),
      Crop.grape => (FarmArt.vine, 0.28 + 0.3 * g, 3, 3),
    };
    final sprite = sprites.art(art, 0.6);
    final anchor = Offset(-sprite.box.left, -sprite.box.top);
    final pixels = sprite.image.width / sprite.box.width;
    final half = FarmLayout.halfOf(FarmThing.field);
    final ripe = _ripe(field, center, t);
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
      final scale = base * ripe / pixels;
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
      spritePaint,
    );
  }

  double _hop(Wanderer a, double t) {
    final start = hops[a];
    return start == null ? 0 : hopHeight(t - start);
  }

  @override
  bool shouldRepaint(FarmPainter old) =>
      old.farm != farm ||
      old.draft != draft ||
      old.editing != editing ||
      old.tool != tool ||
      old.sprites != sprites ||
      old.layer != layer ||
      old.viewport != viewport ||
      old.animate != animate ||
      old.night != night;
}

/// Çiftliğin tek karelik resmi (paylaşım görseli): açılıştaki bakış, balon ve
/// tabela yok.
void paintFarmStill(Canvas canvas, Size size, FarmState farm) {
  final scale = FarmLayout.homeScale(size);
  final empty = ui.PictureRecorder();
  Canvas(empty);
  final terrain = recordTerrain();
  final layer = recordLayer(farm);
  final signs = empty.endRecording();
  final sprites = FarmSprites(scale);
  final items = farm.placed.toList();
  final clock = ValueNotifier<double>(0);
  final hand = ValueNotifier<Offset?>(null);
  final view = TransformationController();
  final at = FarmLayout.homeCorner(size) - FarmLayout.world.topLeft;
  canvas
    ..save()
    ..clipRect(Offset.zero & size)
    ..scale(scale)
    ..translate(-at.dx, -at.dy);
  FarmPainter(
    farm: farm,
    items: items,
    draft: null,
    draftFits: false,
    sprites: sprites,
    terrain: terrain,
    layer: layer,
    signs: signs,
    cows: herdOf(farm, items, cows: true),
    hens: herdOf(farm, items, cows: false),
    hops: const {},
    clock: clock,
    view: view,
    viewport: size,
    animate: false,
    night: false,
    calm: true,
    editing: false,
    tool: null,
    hand: hand,
    pops: const [],
  ).paint(canvas, FarmLayout.world.size);
  canvas.restore();
  for (final p in [terrain, layer, signs]) {
    p.dispose();
  }
  sprites.dispose();
  clock.dispose();
  hand.dispose();
  view.dispose();
}
