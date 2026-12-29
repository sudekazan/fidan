import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/motion.dart';
import '../../core/rules/farm_rules.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/settings/settings.dart';
import 'farm_animals.dart';
import 'farm_effects.dart';
import 'farm_painter.dart';
import 'farm_placement.dart';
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
  final _pops = <FarmPop>[];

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
      ..removeWhere((p) => _clock.value - p.start > FarmPop.seconds)
      ..add(
        FarmPop(
          FarmLayout.center(item) + Offset(0, bodyOf(item.thing).top - 14),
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
    _cows = herdOf(widget.farm, _items, cows: true, now: _cows);
    _hens = herdOf(widget.farm, _items, cows: false, now: _hens);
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
      bodyOf(item.thing).contains(p - FarmLayout.center(item));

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
    for (final b in bubblesOf(widget.farm)) {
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
                        painter: FarmPainter(
                          farm: widget.farm,
                          items: _items.toList(),
                          draft: draft,
                          draftFits: draft != null && widget.farm.fits(draft),
                          sprites: _sprites!,
                          terrain: _terrain,
                          layer: _layer ??= recordLayer(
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
                      Offset(0, bodyOf(draft.thing).top - 16);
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
