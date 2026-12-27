import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/motion.dart';
import '../../core/rules/farm_rules.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/settings/settings.dart';
import '../../core/theme/app_typography.dart';
import '../forest/art/art.dart';
import '../forest/art/art_data.g.dart';
import '../forest/art/forest_palette.dart';
import 'art/farm_art.dart';
import 'art/farm_palette.dart';
import 'farm_animals.dart';
import 'farm_editing.dart';
import 'farm_ground.dart';
import 'farm_layout.dart';
import 'farm_model.dart';
import 'farm_sprites.dart';
import 'farm_tool.dart';
import 'farm_work.dart';

/// Kaydırılıp yakınlaştırılan canlı çiftlik. Düzenleme açıkken nesneler
/// seçilip sürüklenir; durumu üst ekran tutar.
class FarmScene extends ConsumerStatefulWidget {
  const FarmScene({
    super.key,
    required this.farm,
    this.night = false,
    this.calm = false,
    this.signs = true,
    this.top = 0,
    this.editing = false,
    this.draft,
    this.controls,
    this.onPick,
    this.onDraftMoved,
    this.onParcel,
    this.levelText,
    this.label,
    this.tool,
    this.onItem,
    this.onWork,
    this.onWorkEnd,
  });

  final FarmState farm;

  /// Koyu temada sahne hafifçe koyulaşır, fenerler yanar.
  final bool night;

  /// Odak sırasında: balon, tabela ve "beni topla" hareketi yok; pil için
  /// saniyede 30 kare çizilir.
  final bool calm;

  /// Satılık parsellerin tabelaları görünsün mü?
  final bool signs;

  /// Üstte düğmelerin örttüğü yer; harita açılırken altından başlar.
  final double top;

  /// Kare çizgileri görünür; dokunmak nesneyi seçer.
  final bool editing;

  /// Yeri değiştirilen nesne, o anki yeriyle. Haritada olmayabilir (yeni).
  final FarmItem? draft;

  /// Taşınan nesnenin üstünde duran düğmeler.
  final Widget? controls;

  /// Düzenlerken dokunulan ya da her zaman basılı tutulan nesne.
  final ValueChanged<FarmItem>? onPick;
  final ValueChanged<FarmItem>? onDraftMoved;

  /// Satın alınmamış parsele dokunuldu.
  final ValueChanged<FarmParcel>? onParcel;

  /// Seviyesi gelmemiş parselin tabelası.
  final String Function(int level)? levelText;

  /// Ekran okuyucunun harita yerine okuduğu özet.
  final String? label;

  /// Elde tutulan orak ya da tohum; tarlaların üstünde gezdirilir.
  final FarmTool? tool;

  /// Tarlaya, ağıla, ahıra, kümese ya da ağaca dokunuldu. Boş yerse null.
  final ValueChanged<FarmItem?>? onItem;

  /// [tool] bu tarlanın üstünden geçti; her sürüklemede tarla başına bir kez.
  final ValueChanged<FarmItem>? onWork;
  final VoidCallback? onWorkEnd;

  @override
  ConsumerState<FarmScene> createState() => FarmSceneState();
}

/// Hazır mahsulün "beni topla" hareketi: iki kez hafifçe büyüyüp küçülür,
/// sonra dinlenir. 1 olağan boydur.
double ripePulse(double t) {
  final p = t % 2.4;
  if (p >= 1.2) return 1;
  final swell = math.sin(p / 1.2 * 2 * math.pi);
  return 1 + 0.13 * swell * swell * (1 - 0.3 * p);
}

/// Toplanınca yükselip kaybolan "+3".
class _Pop {
  _Pop(this.at, int coins, this.start)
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

/// Balon: yeri, simgesi ve ait olduğu nesne. Aynı üründen kaç tane hazır
/// olursa olsun tek balon yeter.
typedef _Bubble = ({Offset at, FarmArt icon, FarmItem item});

List<_Bubble> _bubblesOf(FarmState farm) {
  final ready = farm.readyIds;
  FarmItem? field(bool Function(FarmItem f) test) =>
      farm.fields.where((f) => f.cell != null && test(f)).firstOrNull;
  FarmItem? pen(FarmThing thing, List<FarmAnimal> animals) =>
      animals.any((a) => ready.contains(a.id)) ? farm.first(thing) : null;
  return [
    for (final crop in Crop.values)
      if (field((f) => f.ready && f.crop == crop) case final f?)
        (
          at: FarmLayout.center(f) - const Offset(0, 48),
          icon: iconOfCrop(crop),
          item: f,
        ),
    // Boş tarla ekilmeyi hatırlatır.
    if (field((f) => f.crop == null) case final f?)
      (
        at: FarmLayout.center(f) - const Offset(0, 30),
        icon: FarmArt.wheatSprout,
        item: f,
      ),
    if (pen(FarmThing.cowPen, farm.cows) case final p?)
      (
        at: FarmLayout.center(p) - const Offset(0, 82),
        icon: FarmArt.iconMilk,
        item: p,
      ),
    if (pen(FarmThing.henPen, farm.hens) case final p?)
      (
        at: FarmLayout.center(p) - const Offset(34, 62),
        icon: FarmArt.iconEgg,
        item: p,
      ),
    if (farm.placed
            .where((i) => i.thing == FarmThing.tree && i.ready)
            .firstOrNull
        case final tree?)
      (
        at: _treeSpot(tree) - const Offset(0, 84),
        icon: FarmArt.iconFruit,
        item: tree,
      ),
  ];
}

/// Süren sürükleme: hangi parmak, hangi nesne, nesnenin ortasına uzaklık.
typedef _Drag = ({int pointer, String id, Offset grab});

class FarmSceneState extends ConsumerState<FarmScene>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final _clock = ValueNotifier<double>(0);
  final _view = TransformationController();
  Duration _last = Duration.zero;
  Size? _viewport;

  FarmSprites? _sprites;
  final _terrain = recordTerrain();

  /// Bakımsız parseller, kareler ve nesnelerin yere ait parçaları.
  ui.Picture? _layer;
  ui.Picture? _signs;
  List<Wanderer> _cows = const [];
  List<Wanderer> _hens = const [];

  /// Dokunulan hayvanın zıplamaya başladığı an.
  final _hops = <Wanderer, double>{};

  _Drag? _drag;

  /// Orak ya da tohumla süren sürükleme: parmak ve üstünden geçilen tarlalar.
  int? _sweeper;
  Offset? _sweptTo;
  final _swept = <String>{};

  /// Elin haritadaki yeri; alet orada çizilir.
  final _hand = ValueNotifier<Offset?>(null);
  final _pops = <_Pop>[];

  /// Son basan parmak ve ekrandaki yeri.
  int _pointer = 0;
  Offset _finger = Offset.zero;

  /// Ekranın ortasındaki harita noktası; yeni nesne buraya konur.
  Offset get viewCenter =>
      _toWorld((_viewport ?? Size.zero).center(Offset.zero));

  /// [item] ekranda rahat görünmüyorsa haritayı ona kaydırır.
  void lookAt(FarmItem item) {
    final viewport = _viewport;
    if (viewport == null || item.cell == null) return;
    final m = _view.value.clone();
    final scale = m.entry(0, 0);
    final at = (FarmLayout.center(item) - FarmLayout.world.topLeft) * scale;
    final now = m.getTranslation();
    final safe = const EdgeInsets.fromLTRB(
      80,
      160,
      80,
      240,
    ).deflateRect(Offset.zero & viewport);
    if (safe.contains(at + Offset(now.x, now.y))) return;
    final world = FarmLayout.world.size * scale;
    final to = viewport.center(Offset.zero) - at;
    m.setTranslationRaw(
      to.dx.clamp(viewport.width - world.width, 0.0),
      to.dy.clamp(viewport.height - world.height, 0.0),
      0,
    );
    _view.value = m;
  }

  /// [item] üstünde "+[coins]" yükselir. Sahne dururken gösterilmez.
  void pop(FarmItem item, int coins) {
    if (coins <= 0 || !_ticker.isActive) return;
    _pops
      ..removeWhere((p) => _clock.value - p.start > _Pop.seconds)
      ..add(
        _Pop(
          FarmLayout.center(item) + Offset(0, _bodyOf(item.thing).top - 14),
          coins,
          _clock.value,
        ),
      );
  }

  Offset _toWorld(Offset local) =>
      _view.toScene(local) + FarmLayout.world.topLeft;

  /// Taşınan nesnenin geçici yeriyle birlikte haritadakiler.
  Iterable<FarmItem> get _items => widget.draft == null
      ? widget.farm.placed
      : [
          ...widget.farm.placed.where((i) => i.id != widget.draft!.id),
          widget.draft!,
        ];

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((elapsed) {
      if (widget.calm && (elapsed - _last).inMilliseconds < 30) return;
      final dt = (elapsed - _last).inMicroseconds / 1e6;
      _last = elapsed;
      _clock.value += dt;
      _panAtEdge(dt);
    });
    _placeAnimals();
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
    // Tabelaların dili değişmiş olabilir.
    _dropLayer();
  }

  @override
  void didUpdateWidget(FarmScene oldWidget) {
    super.didUpdateWidget(oldWidget);
    final farmChanged = oldWidget.farm != widget.farm;
    if (farmChanged ||
        oldWidget.editing != widget.editing ||
        oldWidget.draft?.id != widget.draft?.id) {
      _dropLayer();
    }
    if (farmChanged || oldWidget.draft != widget.draft) _placeAnimals();
    if (widget.draft == null) _drag = null;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _clock.dispose();
    _hand.dispose();
    _view.dispose();
    _terrain.dispose();
    _dropLayer();
    _sprites?.dispose();
    super.dispose();
  }

  void _dropLayer() {
    _layer?.dispose();
    _layer = null;
    _signs?.dispose();
    _signs = null;
  }

  /// Sıradaki parsellerin tabelaları; hiçbir şeyin arkasında kalmaz.
  ui.Picture _recordSigns() {
    final farm = widget.farm;
    final recorder = ui.PictureRecorder();
    final ground = FarmGround(Canvas(recorder));
    if (widget.calm || !widget.signs) return recorder.endRecording();
    for (final p in FarmParcel.values.where(farm.reaches)) {
      ground.sign(
        FarmLayout.signs[p]!,
        level: farm.level >= parcelLevel
            ? null
            : widget.levelText?.call(parcelLevel) ?? '',
      );
    }
    return recorder.endRecording();
  }

  void _placeAnimals() {
    _cows = _herdOf(widget.farm, _items, cows: true, now: _cows);
    _hens = _herdOf(widget.farm, _items, cows: false, now: _hens);
    _hops.removeWhere((a, _) => !_cows.contains(a) && !_hens.contains(a));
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
    final scale = FarmLayout.homeScale(viewport);
    final at =
        FarmLayout.homeCorner(viewport, top: widget.top) -
        FarmLayout.world.topLeft;
    _view.value = Matrix4.identity()
      ..translateByDouble(-at.dx * scale, -at.dy * scale, 0, 1)
      ..scaleByDouble(scale, scale, 1, 1);
  }

  // ---------------------------------------------------------------- Dokunma

  /// Ayarda titreşim açıksa çalar.
  void haptic(Future<void> Function() play) {
    if (ref.read(settingsProvider).haptics) play();
  }

  /// Bu noktadaki en öndeki nesne.
  FarmItem? _itemAt(Offset p) {
    final items = _items.toList()
      ..sort(
        (a, b) => FarmLayout.center(b).dy.compareTo(FarmLayout.center(a).dy),
      );
    return items.where((i) => _hits(i, p)).firstOrNull;
  }

  bool _hits(FarmItem item, Offset p) =>
      FarmLayout.footprint(item.thing, item.cell!).contains(p) ||
      _bodyOf(item.thing).contains(p - FarmLayout.center(item));

  void _onTap(Offset p, {required bool animate}) {
    if (widget.editing) {
      final item = _itemAt(p);
      if (item != null && item.id != widget.draft?.id) {
        haptic(HapticFeedback.selectionClick);
        widget.onPick?.call(item);
        return;
      }
    } else if (widget.tool != null) {
      // Tarlaya basınca iş başladı; başka yere dokunmak aleti bırakır.
      if (_fieldAt(p) == null) widget.onItem?.call(null);
      return;
    } else {
      final item = _workAt(p, animate: animate);
      widget.onItem?.call(item);
      if (item != null) return;
    }
    final parcel = FarmLayout.parcelAt(p);
    if (parcel != null && !widget.farm.parcels.contains(parcel)) {
      widget.onParcel?.call(parcel);
    }
  }

  /// Dokunulan balonun, hayvanın, tarlanın ya da ağacın nesnesi.
  FarmItem? _workAt(Offset p, {required bool animate}) {
    for (final b in _bubblesOf(widget.farm)) {
      if ((b.at - p).distance < 26) return b.item;
    }
    // Tabela, arkasındaki ahırdan ya da ağaçtan önce gelir.
    final onSign = FarmLayout.signs.entries.any(
      (s) =>
          widget.farm.reaches(s.key) &&
          const Rect.fromLTRB(-24, -50, 24, 8).contains(p - s.value),
    );
    if (onSign) return null;
    if (_tapAnimal(p, animate: animate) case final pen?) {
      return widget.farm.first(pen);
    }
    final item = _itemAt(p);
    return item != null &&
            (item.thing == FarmThing.field ||
                item.thing == FarmThing.barn ||
                Gathering.of(item.thing) != null)
        ? item
        : null;
  }

  /// Bu noktadaki tarla; ekinin boyu da sayılır.
  FarmItem? _fieldAt(Offset p) => widget.farm.placed
      .where(
        (i) =>
            i.thing == FarmThing.field &&
            (FarmLayout.footprint(i.thing, i.cell!).contains(p) ||
                FarmLayout.footprint(
                  i.thing,
                  i.cell!,
                ).contains(p + const Offset(0, 14))),
      )
      .firstOrNull;

  /// Aletle [global] noktasına gelindi. Alt kutudaki aleti sürükleyince de
  /// çağrılır; hızlı geçilen tarlalar atlanmasın diye ara noktalara bakar.
  void sweepTo(Offset global) {
    if (widget.tool == null) return;
    final box = context.findRenderObject()! as RenderBox;
    final to = _toWorld(box.globalToLocal(global));
    final from = _sweptTo ?? to;
    _sweptTo = to;
    _hand.value = to;
    final steps = math.max(1, ((to - from).distance / 8).ceil());
    for (var k = 1; k <= steps; k++) {
      final field = _fieldAt(Offset.lerp(from, to, k / steps)!);
      if (field != null && _swept.add(field.id)) widget.onWork?.call(field);
    }
  }

  void endSweep() {
    final worked = _swept.isNotEmpty;
    _swept.clear();
    _sweptTo = null;
    _hand.value = null;
    if (worked) widget.onWorkEnd?.call();
  }

  /// Dokunulan hayvan zıplar; ağılını ya da kümesini döndürür.
  FarmThing? _tapAnimal(Offset p, {required bool animate}) {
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
    if (hit == null) return null;
    haptic(HapticFeedback.lightImpact);
    if (animate) _hops[hit] = _clock.value;
    return _cows.contains(hit) ? FarmThing.cowPen : FarmThing.henPen;
  }

  void _onLongPress(Offset p) {
    final item = _itemAt(p);
    if (item == null || widget.onPick == null || widget.tool != null) return;
    haptic(HapticFeedback.mediumImpact);
    if (item.id != widget.draft?.id) widget.onPick!(item);
    _startDrag(item, p);
  }

  void _startDrag(FarmItem item, Offset p) => setState(
    () => _drag = (
      pointer: _pointer,
      id: item.id,
      grab: FarmLayout.center(item) - p,
    ),
  );

  void _onPointerDown(PointerDownEvent e) {
    if (_drag != null || _sweeper != null) return;
    _pointer = e.pointer;
    _finger = e.localPosition;
    if (widget.tool != null && _fieldAt(_toWorld(e.localPosition)) != null) {
      setState(() => _sweeper = e.pointer);
      sweepTo(e.position);
      return;
    }
    final draft = widget.draft;
    if (draft == null) return;
    final p = _toWorld(e.localPosition);
    if (_hits(draft, p)) _startDrag(draft, p);
  }

  void _onPointerMove(PointerMoveEvent e) {
    if (e.pointer == _sweeper) sweepTo(e.position);
    if (e.pointer != _drag?.pointer) return;
    _finger = e.localPosition;
    _dragToFinger();
  }

  void _onPointerEnd(PointerEvent e) {
    if (e.pointer == _drag?.pointer) setState(() => _drag = null);
    if (e.pointer == _sweeper) {
      setState(() => _sweeper = null);
      endSweep();
    }
  }

  void _dragToFinger() {
    final draft = widget.draft;
    if (draft == null || draft.id != _drag?.id) return;
    final cell = FarmLayout.snap(draft.thing, _toWorld(_finger) + _drag!.grab);
    if (cell == draft.cell) return;
    // Harita dışına sürüklenemez.
    final center = FarmLayout.centerOf(draft.thing, cell);
    if (!FarmLayout.world.contains(center)) return;
    haptic(HapticFeedback.selectionClick);
    widget.onDraftMoved?.call(draft.at(cell));
  }

  /// Nesne ekranın kenarına getirilince harita o yöne kayar.
  void _panAtEdge(double dt) {
    final viewport = _viewport;
    if (_drag == null || viewport == null) return;
    // Üstte başlık, altta depo durduğu için oralarda kenar daha içeride.
    const edges = EdgeInsets.fromLTRB(44, 130, 44, 210);
    final safe = edges.deflateRect(Offset.zero & viewport);
    final push = Offset(
      _finger.dx < safe.left
          ? 1
          : _finger.dx > safe.right
          ? -1
          : 0,
      _finger.dy < safe.top
          ? 1
          : _finger.dy > safe.bottom
          ? -1
          : 0,
    );
    if (push == Offset.zero) return;
    final m = _view.value.clone();
    final scale = m.entry(0, 0);
    final at = m.getTranslation();
    final world = FarmLayout.world.size * scale;
    final x = (at.x + push.dx * 260 * dt).clamp(
      viewport.width - world.width,
      0,
    );
    final y = (at.y + push.dy * 260 * dt).clamp(
      viewport.height - world.height,
      0,
    );
    m.setTranslationRaw(x.toDouble(), y.toDouble(), 0);
    _view.value = m;
    _dragToFinger();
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
        final draft = widget.draft;
        return Stack(
          fit: StackFit.expand,
          children: [
            Semantics(
              label: widget.label,
              image: true,
              excludeSemantics: true,
              child: Listener(
                onPointerDown: _onPointerDown,
                onPointerMove: _onPointerMove,
                onPointerUp: _onPointerEnd,
                onPointerCancel: _onPointerEnd,
                child: InteractiveViewer(
                  transformationController: _view,
                  constrained: false,
                  panEnabled: _drag == null && _sweeper == null,
                  scaleEnabled: _drag == null && _sweeper == null,
                  minScale: minScale,
                  maxScale: math.max(2.6, minScale * 2),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapUp: (d) => _onTap(
                      d.localPosition + FarmLayout.world.topLeft,
                      animate: animate,
                    ),
                    onLongPressStart: (d) => _onLongPress(
                      d.localPosition + FarmLayout.world.topLeft,
                    ),
                    child: RepaintBoundary(
                      child: CustomPaint(
                        size: FarmLayout.world.size,
                        isComplex: true,
                        willChange: animate,
                        painter: _FarmPainter(
                          farm: widget.farm,
                          items: _items.toList(),
                          draft: draft,
                          draftFits: draft != null && widget.farm.fits(draft),
                          sprites: _sprites!,
                          terrain: _terrain,
                          layer: _layer ??= _recordLayer(
                            widget.farm,
                            editing: widget.editing,
                            lifted: draft?.id,
                          ),
                          signs: _signs ??= _recordSigns(),
                          cows: _cows,
                          hens: _hens,
                          hops: _hops,
                          clock: _clock,
                          view: _view,
                          viewport: viewport,
                          animate: animate,
                          night: widget.night,
                          calm: widget.calm,
                          editing: widget.editing,
                          tool: widget.tool,
                          hand: _hand,
                          pops: _pops,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (draft != null && widget.controls != null)
              AnimatedBuilder(
                animation: _view,
                builder: (context, child) {
                  final top =
                      FarmLayout.center(draft) +
                      Offset(0, _bodyOf(draft.thing).top - 16);
                  final at = MatrixUtils.transformPoint(
                    _view.value,
                    top - FarmLayout.world.topLeft,
                  );
                  return Positioned.fill(
                    child: CustomSingleChildLayout(
                      delegate: _AboveDraft(at),
                      child: child,
                    ),
                  );
                },
                child: widget.controls,
              ),
          ],
        );
      },
    );
  }
}

/// Düğmeleri nesnenin üstüne ortalar; yazı büyüse de ekrandan taşırmaz.
class _AboveDraft extends SingleChildLayoutDelegate {
  const _AboveDraft(this.at);
  final Offset at;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size child) {
    const edge = AppSpacing.s;
    final bottom = at.dy.clamp(170.0, math.max(170.0, size.height - 220));
    return Offset(
      (at.dx - child.width / 2).clamp(
        edge,
        math.max(edge, size.width - child.width - edge),
      ),
      math.max(bottom - child.height, 122),
    );
  }

  @override
  bool shouldRelayout(_AboveDraft old) => old.at != at;
}

/// Satılmamış arazi, tarlalar ve öbür kıpırdamayan zemin.
ui.Picture _recordLayer(
  FarmState farm, {
  bool editing = false,
  String? lifted,
}) {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final ground = FarmGround(canvas);
  final locked = [
    for (final p in FarmParcel.values)
      if (!farm.parcels.contains(p)) p,
  ];
  for (final zone in FarmZone.values) {
    final here = locked.where((p) => p.zone == zone);
    if (here.isEmpty) continue;
    canvas
      ..save()
      ..clipPath(FarmLayout.shore(zone));
    for (final p in here) {
      ground.wild(p, next: farm.reaches(p));
    }
    canvas.restore();
  }
  ground.tufts([
    for (final e in FarmLayout.land.entries)
      if (!farm.parcels.contains(e.value)) e.key,
  ]);
  // İki yanı da satılmamış çitlerin önünde ya da arkasında bir şey duramaz;
  // her karede yeniden sıralanmasınlar diye zemine çizilir.
  ground.parcelFences([
    for (final e in FarmLayout.borders)
      if (!farm.parcels.contains(e.$3) && !farm.parcels.contains(e.$4))
        (e.$1, e.$2),
  ]);
  if (farm.parcels.contains(FarmParcel.far1)) ground.bridge();
  if (editing) ground.grid(farm.parcels);
  for (final item in farm.placed) {
    item.id == lifted ? ground.origin(item) : ground.item(item);
  }
  return recorder.endRecording();
}

/// Ağılında ya da kümesinde gezen hayvanlar. Çit yerinde durdukça [now]
/// kaldığı gibi gezer.
List<Wanderer> _herdOf(
  FarmState farm,
  Iterable<FarmItem> items, {
  required bool cows,
  List<Wanderer> now = const [],
}) {
  final pen = cows ? FarmThing.cowPen : FarmThing.henPen;
  final count = cows ? farm.cows.length : farm.hens.length;
  final item = items.where((i) => i.thing == pen).firstOrNull;
  if (item == null) return const [];
  final center = FarmLayout.center(item);
  if (now.length == count && (count == 0 || now.first.pen == center)) {
    return now;
  }
  // Çitin kenarına değmesinler.
  final half = FarmLayout.halfOf(pen) * 0.92;
  return [
    for (var k = 0; k < count; k++)
      cows
          ? Wanderer(
              index: k,
              count: count,
              pen: center,
              half: half,
              period: 13 + k * 1.3,
              speed: 9,
              strideLength: 13,
              pecks: false,
            )
          : Wanderer(
              index: k,
              count: count,
              pen: center,
              half: half,
              period: 6 + (k * 0.7) % 3,
              speed: 17,
              strideLength: 7,
              pecks: true,
              backMargin: 0.38,
            ),
  ];
}

/// Çiftliğin tek karelik resmi (paylaşım görseli): açılıştaki bakış, balon ve
/// tabela yok.
void paintFarmStill(Canvas canvas, Size size, FarmState farm) {
  final scale = FarmLayout.homeScale(size);
  final empty = ui.PictureRecorder();
  Canvas(empty);
  final terrain = recordTerrain();
  final layer = _recordLayer(farm);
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
  _FarmPainter(
    farm: farm,
    items: items,
    draft: null,
    draftFits: false,
    sprites: sprites,
    terrain: terrain,
    layer: layer,
    signs: signs,
    cows: _herdOf(farm, items, cows: true),
    hens: _herdOf(farm, items, cows: false),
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

const _treeScale = 0.56;
const _cowScale = 0.62;
const _henScale = 0.72;

/// Nesnenin ortasına göre gövdesi: dokunma alanı ve düğmelerin yüksekliği.
Rect _bodyOf(FarmThing thing) => switch (thing) {
  FarmThing.house => const Rect.fromLTRB(-52, -112, 54, 20),
  FarmThing.barn => const Rect.fromLTRB(-64, -108, 72, 30),
  FarmThing.board => const Rect.fromLTRB(-28, -48, 28, 8),
  FarmThing.tree => const Rect.fromLTRB(-24, -82, 24, 8),
  FarmThing.bench => const Rect.fromLTRB(-24, -34, 26, 8),
  FarmThing.lantern => const Rect.fromLTRB(-14, -66, 14, 6),
  FarmThing.scarecrow => const Rect.fromLTRB(-28, -68, 28, 6),
  FarmThing.well => const Rect.fromLTRB(-26, -66, 28, 14),
  FarmThing.fountain => const Rect.fromLTRB(-36, -54, 36, 20),
  FarmThing.windmill => const Rect.fromLTRB(-32, -112, 32, 16),
  FarmThing.cowPen => const Rect.fromLTRB(-20, -76, 20, 0),
  FarmThing.henPen => const Rect.fromLTRB(-20, -84, 54, 0),
  _ => const Rect.fromLTRB(-16, -26, 16, 6),
};

/// Ağaçlar kareye dizilmiş durmasın diye birkaç birim kaydırılır.
Offset _treeSpot(FarmItem tree) {
  final (i, j) = tree.cell!;
  double h(int a) {
    final v = math.sin(i * 12.9898 + j * 78.233 + a * 37.7) * 43758.5453;
    return v - v.floorToDouble() - 0.5;
  }

  return FarmLayout.center(tree) + Offset(h(1) * 12, 3 + h(2) * 6);
}

final _imagePaint = Paint()..filterQuality = FilterQuality.medium;

void _drawSprite(Canvas canvas, FarmSprite s, Offset at, double scale) =>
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

typedef _Item = (double depth, void Function(Canvas canvas, double t) paint);

class _FarmPainter extends CustomPainter {
  _FarmPainter({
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
  }) : _bubbles = editing || calm || tool != null ? const [] : _bubblesOf(farm),
       super(repaint: Listenable.merge([clock, hand])) {
    _still = [
      for (final i in items)
        if (i.id != draft?.id) ..._parts(i),
      ..._borders(),
    ];
    _lifted = draft == null ? const [] : _parts(draft!);
  }

  static const _houseScale = 0.92;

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
  final List<_Pop> pops;
  final List<_Bubble> _bubbles;
  final bool animate;
  final bool night;
  final bool calm;
  final bool editing;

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
    _paintShimmer(canvas, t);
    canvas.drawPicture(layer);

    _paintSorted(canvas, [
      ..._still,
      if (draft?.thing != FarmThing.cowPen) ..._cowItems(t),
      if (draft?.thing != FarmThing.henPen) ..._henItems(t),
    ], t);
    if (items.where((i) => i.thing == FarmThing.house).firstOrNull
        case final house?) {
      _paintSmoke(canvas, FarmLayout.center(house) - const Offset(11, 117), t);
    }
    canvas.drawPicture(signs);
    if (night) {
      _paintNight(canvas);
      _paintFireflies(canvas, t);
    } else {
      _paintButterflies(canvas, t);
    }
    // Balon ve coin gecede de parlak kalır.
    _paintBubbles(canvas, t);
    _paintPops(canvas, t);
    if ((tool, hand.value) case (final tool?, final at?)) {
      // Parmağın altında kalmasın diye biraz yukarıda durur.
      _sprite(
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

  /// Ay ışığı her şeyi maviye çeker; evin pencereleri ve fenerler yanar.
  void _paintNight(Canvas canvas) {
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
            ..scale(_houseScale)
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
  static final _windows = Path()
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
  void _paintFireflies(Canvas canvas, double t) {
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

  List<_Item> _cowItems(double t) => [
    for (final (k, cow) in cows.indexed)
      if (cow.at(t) case final pose)
        (pose.position.dy, (c, t) => _paintCow(c, pose, k, _hop(cow, t), t)),
  ];

  List<_Item> _henItems(double t) => [
    for (final (k, hen) in hens.indexed)
      if (hen.at(t) case final pose)
        (pose.position.dy, (c, t) => _paintHen(c, pose, k, _hop(hen, t))),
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
          _sprite(c, sprites.art(art, 1), at + shift, scale);
          return;
        }
        c
          ..save()
          ..translate(at.dx + shift.dx, at.dy + shift.dy)
          ..scale(-1, 1);
        _sprite(c, sprites.art(art, 1), Offset.zero, scale);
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
      FarmThing.house => [art(FarmArt.house, scale: _houseScale)],
      FarmThing.board => [
        art(FarmArt.board, shift: const Offset(0, 4), scale: 0.95),
      ],
      FarmThing.bale => [
        art(FarmArt.bale, shift: const Offset(0, 6), scale: 0.8),
      ],
      FarmThing.tree => [
        if (_treeSpot(item) case final spot)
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
    _sprite(canvas, sprites.art(FarmArt.fountainJets, 1), Offset.zero, 1);
    canvas.restore();
  }

  /// Yel değirmeninin kanatları.
  void _paintSail(Canvas canvas, Offset at, double t) {
    canvas
      ..save()
      ..translate(at.dx, at.dy - 68)
      ..rotate(0.38 + (animate ? t * 0.55 : 0));
    _sprite(canvas, sprites.art(FarmArt.windmillSail, 1), Offset.zero, 1);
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

  void _sprite(Canvas canvas, FarmSprite s, Offset at, double scale) =>
      _drawSprite(canvas, s, at, scale);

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

  /// Derenin kıvrımını izleyen parıltıların yeri ve uzunluğu.
  static final _shimmer = [
    for (var k = 0; k < 26; k++)
      if (FarmLayout.world.left + (k + 0.4) * FarmLayout.world.width / 26
          case final x)
        (
          Offset(x, FarmLayout.shoreAt(x) + 48 + (k * 7 % 5) * 23),
          24.0 + k * 5 % 12,
        ),
  ];

  void _paintShimmer(Canvas canvas, double t) {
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

  void _paintSmoke(Canvas canvas, Offset chimney, double t) {
    if (!animate) return;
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

  void _paintPops(Canvas canvas, double t) {
    for (final pop in pops) {
      final p = (t - pop.start) / _Pop.seconds;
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
  void _paintBubbles(Canvas canvas, double t) {
    for (var k = 0; k < _bubbles.length; k++) {
      final (:at, :icon, item: _) = _bubbles[k];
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
      old.draft != draft ||
      old.editing != editing ||
      old.tool != tool ||
      old.sprites != sprites ||
      old.layer != layer ||
      old.viewport != viewport ||
      old.animate != animate ||
      old.night != night;
}
