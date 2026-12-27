import 'dart:math' as math;
import 'dart:ui';

import '../../core/rules/farm_rules.dart';
import 'farm_model.dart';

/// Çiftlik haritasının ölçüleri. Birim: taslaktaki piksel;
/// telefonda yakınlaştırma 1 iken 1 birim = 1 pt.
abstract final class FarmLayout {
  /// Kaydırılabilen dünya: çiftliğin dört yanında satılık parseller, önünde
  /// dere ve karşı kıyı.
  static const world = Rect.fromLTRB(-760, -280, 1160, 1260);

  /// Açılışta görünen bölüm. Dünya bundan büyük olduğu için harita ilk
  /// andan itibaren her yöne kayar.
  static const frame = Rect.fromLTRB(-150, 30, 540, 930);

  /// Açılışta ekranın ortasına gelen nokta.
  static const home = Offset(203, 440);

  // ---------------------------------------------------------------- Kareler

  /// Bir karenin (eşkenar dörtgen) yarı ölçüleri.
  static const tile = Size(23, 12.5);

  /// (0, 0) karesinin arka köşesi.
  static const _origin = Offset(198, 434.5);

  static Offset _corner(double i, double j) =>
      _origin + Offset((i - j) * tile.width, (i + j) * tile.height);

  static Offset cellCenter(Cell c) => _corner(c.$1 + 0.5, c.$2 + 0.5);

  /// [thing] bu kareye konunca ortası nereye gelir?
  static Offset centerOf(FarmThing thing, Cell c) =>
      _corner(c.$1 + thing.width / 2, c.$2 + thing.height / 2);

  static Offset center(FarmItem item) => centerOf(item.thing, item.cell!);

  /// Ortası [p]'ye en yakın gelecek kare.
  static Cell snap(FarmThing thing, Offset p) {
    final d = p - _origin;
    final u = d.dx / tile.width, v = d.dy / tile.height;
    return (
      ((u + v) / 2 - thing.width / 2).round(),
      ((v - u) / 2 - thing.height / 2).round(),
    );
  }

  /// Nesnenin kapladığı alan.
  static Path footprint(FarmThing thing, Cell c) {
    final i = c.$1.toDouble(), j = c.$2.toDouble();
    return Path()..addPolygon([
      _corner(i, j),
      _corner(i + thing.width, j),
      _corner(i + thing.width, j + thing.height),
      _corner(i, j + thing.height),
    ], true);
  }

  static Size halfOf(FarmThing thing) =>
      Size(tile.width * thing.width, tile.height * thing.height);

  /// Ahır ve silosu tek nesnedir; ikisinin yeri alanın ortasına göre.
  static const barnShift = Offset(11.5, 6);
  static const siloShift = Offset(-44, -24);

  /// Kümesin çitin içindeki yeri.
  static const coopShift = Offset(26, -16);

  static Offset inDiamond(Offset center, Size half, double a, double b) =>
      Offset(
        center.dx + (a - b) * half.width,
        center.dy + (a + b - 1) * half.height,
      );

  static Path diamond(Offset c, Size half, {double inset = 1}) {
    final u = half.width * inset, v = half.height * inset;
    return Path()
      ..moveTo(c.dx, c.dy - v)
      ..lineTo(c.dx + u, c.dy)
      ..lineTo(c.dx, c.dy + v)
      ..lineTo(c.dx - u, c.dy)
      ..close();
  }

  // ---------------------------------------------------------------- Arazi

  /// Evden iskeleye inen, yeri sabit yol.
  static final road = Path()
    ..moveTo(112, 238)
    ..cubicTo(160, 246, 206, 268, 216, 330)
    ..cubicTo(226, 392, 226, 430, 220, 486)
    ..cubicTo(212, 560, 206, 590, 214, 646)
    ..cubicTo(220, 688, 227, 710, 227, 744);

  /// Derenin yakın kıyısından aşağısı.
  static Path stream(double y) => Path()
    ..moveTo(world.left, y + 6)
    ..cubicTo(-650, y - 34, -540, y + 62, -400, y + 34)
    ..cubicTo(-320, y + 18, -240, y + 56, -150, y + 14)
    ..cubicTo(-60, y - 28, 40, y + 34, 170, y)
    ..cubicTo(280, y - 28, 400, y + 60, 540, y - 6)
    ..cubicTo(640, y - 53, 740, y + 34, 880, y + 4)
    ..cubicTo(980, y - 17, 1060, y - 48, world.right, y - 14)
    ..lineTo(world.right, world.bottom)
    ..lineTo(world.left, world.bottom)
    ..close();

  /// Karşı kıyı dereyi aynı kıvrımla izler; dere her yerde bu kadar geniştir.
  static const riverWidth = 165.0;

  static Path farShore(double y) => stream(y + riverWidth);

  static final _stream = stream(742);
  static final _farShore = farShore(742);

  /// Yakın kıyının [x] hizasında başladığı yer.
  static double shoreAt(double x) {
    var y = 660.0;
    while (!_stream.contains(Offset(x, y))) {
      y++;
    }
    return y;
  }

  /// Parsellerin kapladığı kareler: i ve j aralıkları (son değer hariç).
  /// Dıştakiler dünyanın kenarını aşar, böylece boşluk kalmaz.
  static const _end = 90;
  static const _blocks = <FarmParcel, List<(int, int, int, int)>>{
    FarmParcel.home: [
      (-13, -5, -12, 4),
      (-5, 4, -12, 12),
      (4, 11, -3, 12),
      (11, _end, 4, 12),
    ],
    // Sol: eve bitişik üç parsel, arkalarında üç parsel daha.
    FarmParcel.left1: [(4, _end, 12, _end)],
    FarmParcel.left2: [(-13, -5, 4, 15)],
    FarmParcel.left3: [(-5, 4, 12, _end)],
    FarmParcel.left4: [(-13, -5, 15, _end)],
    FarmParcel.left5: [(-23, -13, 6, 17)],
    FarmParcel.left6: [(-23, -13, 17, _end)],
    // Sağ.
    FarmParcel.right1: [(4, 11, -12, -3)],
    FarmParcel.right2: [(11, _end, -5, 4)],
    FarmParcel.right3: [(11, 19, -12, -5)],
    FarmParcel.right4: [(19, _end, -12, -5)],
    FarmParcel.right5: [(-5, 2, -23, -12)],
    FarmParcel.right6: [(2, 11, -23, -12)],
    FarmParcel.right7: [(11, _end, -23, -12)],
    FarmParcel.right8: [(-5, 3, -_end, -23)],
    FarmParcel.right9: [(3, _end, -_end, -23)],
    // Yukarısı: iki sıra.
    FarmParcel.upper1: [(-23, -13, -3, 6)],
    FarmParcel.upper2: [(-13, -5, -21, -12)],
    FarmParcel.upper3: [(-23, -13, -11, -3)],
    FarmParcel.upper4: [(-23, -13, -21, -11)],
    FarmParcel.top1: [(-34, -23, -1, _end)],
    FarmParcel.top2: [(-34, -23, -12, -1)],
    FarmParcel.top3: [(-34, -23, -_end, -12)],
    FarmParcel.top4: [(-_end, -34, -_end, _end)],
    FarmParcel.top5: [(-13, -5, -34, -21)],
    FarmParcel.top6: [(-23, -13, -34, -21)],
    FarmParcel.top7: [(-23, -5, -_end, -34)],
    // Karşı kıyı: köprü ortadaki baklavaya iner, öbürleri onun iki yanında.
    FarmParcel.far1: [(15, 32, 15, 31)],
    FarmParcel.far2: [(15, _end, 31, _end)],
    FarmParcel.far3: [(32, _end, 15, 31)],
    FarmParcel.far4: [(-_end, 15, -_end, _end)],
    FarmParcel.far5: [(15, _end, -_end, 15)],
  };

  static FarmParcel? parcelAt(Offset p) =>
      world.contains(p) ? _parcelAround(p) : null;

  /// Haritanın biraz dışını da bilir; orada en yakın kenara bakar.
  static FarmParcel? _parcelAround(Offset p) {
    final inside = Offset(
      p.dx.clamp(world.left + 1, world.right - 1),
      p.dy.clamp(world.top + 1, world.bottom - 1),
    );
    final far = _farShore.contains(inside);
    if (!far && _stream.contains(inside)) return null;
    final d = p - _origin;
    final u = d.dx / tile.width, v = d.dy / tile.height;
    final i = ((u + v) / 2).floor(), j = ((v - u) / 2).floor();
    for (final MapEntry(:key, :value) in _blocks.entries) {
      if ((key.zone == FarmZone.farBank) != far) continue;
      for (final (i0, i1, j0, j1) in value) {
        if (i >= i0 && i < i1 && j >= j0 && j < j1) return key;
      }
    }
    return null;
  }

  /// Parselin karelerden oluşan sınırı. Suya taşar; çizerken [shore] ile
  /// kesilir.
  static Path outline(FarmParcel parcel) {
    final path = Path();
    for (final (i0, i1, j0, j1) in _blocks[parcel]!) {
      path.addPolygon([
        _corner(i0 + 0.0, j0 + 0.0),
        _corner(i1 + 0.0, j0 + 0.0),
        _corner(i1 + 0.0, j1 + 0.0),
        _corner(i0 + 0.0, j1 + 0.0),
      ], true);
    }
    return path;
  }

  /// Parselin bulunduğu kıyının toprağı.
  static Path shore(FarmZone zone) => zone == FarmZone.farBank
      ? _farShore
      : Path.combine(PathOperation.difference, Path()..addRect(world), _stream);

  /// Kare numaraları haritanın her yerinde bu aralıkta kalır.
  static const _reach = 80;

  /// Üzerine bir şey konabilen kareler ve parselleri. Dere, iskele ve yol
  /// boştur.
  static final Map<Cell, FarmParcel> land = () {
    final roadPoints = [
      for (final m in road.computeMetrics())
        for (var d = 0.0; d <= m.length; d += 8)
          m.getTangentForOffset(d)!.position,
    ];
    final inside = world.deflate(14);
    final out = <Cell, FarmParcel>{};
    for (var i = -_reach; i <= _reach; i++) {
      for (var j = -_reach; j <= _reach; j++) {
        final p = cellCenter((i, j));
        if (!inside.contains(p)) continue;
        final parcel = parcelAt(p);
        // Kıyıya taşmasın diye karenin alt köşesi de karada olmalı.
        if (parcel == null || _nearWater(p)) continue;
        if (roadPoints.any((r) => (r - p).distance < 25)) continue;
        out[(i, j)] = parcel;
      }
    }
    return out;
  }();

  static bool _nearWater(Offset p) {
    final foot = p + Offset(0, tile.height), top = p - Offset(0, tile.height);
    bool wet(Offset at) => _stream.contains(at) && !_farShore.contains(at);
    return wet(foot) || wet(top);
  }

  /// Parselin kaç karesi kullanılabilir?
  static final Map<FarmParcel, int> sizes = () {
    final out = {for (final p in FarmParcel.values) p: 0};
    for (final p in land.values) {
      out[p] = out[p]! + 1;
    }
    return out;
  }();

  /// Birbirine bitişik parseller. Karşı kıyıya iskeleden köprüyle geçilir.
  static final Map<FarmParcel, Set<FarmParcel>> neighbors = () {
    final out = {for (final p in FarmParcel.values) p: <FarmParcel>{}};
    void link(FarmParcel a, FarmParcel? b) {
      if (b == null || a == b) return;
      out[a]!.add(b);
      out[b]!.add(a);
    }

    for (final MapEntry(key: (i, j), value: p) in land.entries) {
      link(p, land[(i + 1, j)]);
      link(p, land[(i, j + 1)]);
    }
    link(FarmParcel.home, FarmParcel.far1);
    return out;
  }();

  /// Parsellerin arasındaki kenarlar: iki ucu ve iki yanındaki parsel.
  /// Kıyıya ve haritanın sonuna kadar uzanır.
  static final List<(Offset, Offset, FarmParcel, FarmParcel)> borders = () {
    // Bir kare dışarıdan başlar ki çit haritanın kenarında bitmesin.
    final area = world.inflate(tile.width * 2);
    final all = <Cell, FarmParcel>{};
    for (var i = -_reach; i <= _reach; i++) {
      for (var j = -_reach; j <= _reach; j++) {
        final p = cellCenter((i, j));
        if (!area.contains(p)) continue;
        final parcel = _parcelAround(p);
        if (parcel == null) continue;
        all[(i, j)] = parcel;
      }
    }
    Offset at(int i, int j) => _corner(i.toDouble(), j.toDouble());
    return [
      for (final MapEntry(key: (i, j), value: p) in all.entries) ...[
        if (all[(i + 1, j)] case final q? when q != p)
          (at(i + 1, j), at(i + 1, j + 1), p, q),
        if (all[(i, j + 1)] case final q? when q != p)
          (at(i, j + 1), at(i + 1, j + 1), p, q),
      ],
    ];
  }();

  /// Parsel tabelasının yeri: ortasından eve doğru biraz kaymış, çitlere
  /// değmeyen kare.
  static final Map<FarmParcel, Offset> signs = () {
    final out = <FarmParcel, Offset>{};
    for (final p in FarmParcel.values) {
      final spots = [
        for (final e in land.entries)
          if (e.value == p) cellCenter(e.key),
      ];
      final middle = spots.reduce((a, b) => a + b) / spots.length.toDouble();
      final near = Offset.lerp(middle, home, 0.2)!;
      bool clear(Offset at) => const [
        Offset(-26, 8),
        Offset(26, 8),
        Offset(-26, -60),
        Offset(26, -60),
      ].every((d) => parcelAt(at + d) == p);
      final open = spots.where(clear).toList();
      out[p] = (open.isEmpty ? spots : open).reduce(
        (a, b) => (a - near).distance <= (b - near).distance ? a : b,
      );
    }
    return out;
  }();

  // ---------------------------------------------------------------- Ölçek

  static double _cover(Size viewport, Rect r) =>
      math.max(viewport.width / r.width, viewport.height / r.height);

  /// En uzak bakış. Dünyanın ekranı kapladığı ölçekten biraz büyük: tam
  /// kaplarsa bir yönde kayacak yer kalmaz.
  static double minScale(Size viewport) => _cover(viewport, world) * 1.2;

  /// Açılıştaki yakınlık. Yatay ekranda bölümün boyu sığar ki evin ve ahırın
  /// tepesi kesilmesin; kısa ekranda nesneler dokunulamayacak kadar küçülmez.
  static double homeScale(Size viewport) {
    final cover = _cover(viewport, frame);
    final scale = viewport.width > viewport.height
        ? math.min(cover, math.max(0.7, viewport.height / frame.height))
        : cover;
    return math.max(scale, minScale(viewport));
  }

  /// Açılışta ekranın sol üst köşesine gelen nokta: çiftliğin tamamı görünür.
  /// Üstteki [top] kadar yeri düğmeler örter; harita o kadar aşağıdan başlar.
  static Offset homeCorner(Size viewport, {double top = 0}) {
    final scale = homeScale(viewport);
    // Bakış açılış bölümünün içinde kalır; ekran ondan genişse ortalanır.
    double start(double view, double from, double to, double home) {
      final size = view / scale;
      if (size >= to - from) return (from + to - size) / 2;
      return (home - size / 2).clamp(from, to - size);
    }

    return Offset(
      start(viewport.width, frame.left, frame.right, home.dx),
      math.max(
        start(viewport.height, frame.top, frame.bottom, home.dy) - top / scale,
        world.top,
      ),
    );
  }
}
