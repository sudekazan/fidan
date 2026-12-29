import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../forest/art/art.dart';
import '../forest/art/tree_art.dart';
import 'art/farm_art.dart';
import 'art/farm_art_data.g.dart';

/// Bir çizimin hazır görüntüsü.
class FarmSprite {
  const FarmSprite(this.image, this.box);
  final ui.Image image;

  /// Çizimin orijine göre kapladığı alan.
  final Rect box;

  Rect get source =>
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble());
}

/// Çizimleri bir kez görüntüye çevirir. Yüzlerce başağı her karede
/// yeniden çizmek yerine hazır görüntü basılır; harita böyle akıcı kalır.
class FarmSprites {
  FarmSprites(this.pixelRatio);

  /// Harita birimi başına piksel.
  final double pixelRatio;
  final _cache = <Object, FarmSprite>{};

  /// [scale] çizimin haritadaki olağan ölçeği; görüntü o boyda hazırlanır.
  FarmSprite art(FarmArt a, double scale) =>
      _cache[a] ??= _bake(farmArt[a]!.box, scale, (canvas) {
        paintArt(canvas, farmArt[a]!.art, const ArtStyle(animate: false));
      });

  FarmSprite tree(String speciesId, double scale) =>
      _cache[speciesId] ??= _bake(artViewBox, scale, (canvas) {
        paintArt(canvas, matureArt(speciesId), const ArtStyle(animate: false));
      });

  FarmSprite _bake(Rect box, double scale, void Function(Canvas) paint) {
    final ppu = pixelRatio * scale;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)
      ..scale(ppu)
      ..translate(-box.left, -box.top);
    paint(canvas);
    final picture = recorder.endRecording();
    final image = picture.toImageSync(
      (box.width * ppu).ceil(),
      (box.height * ppu).ceil(),
    );
    picture.dispose();
    return FarmSprite(image, box);
  }

  void dispose() {
    for (final s in _cache.values) {
      s.image.dispose();
    }
    _cache.clear();
  }
}

/// Hazır görüntüleri basan boya.
final spritePaint = Paint()..filterQuality = FilterQuality.medium;

/// [s] görüntüsünü orijini [at] noktasına gelecek şekilde basar.
void drawSprite(Canvas canvas, FarmSprite s, Offset at, double scale) =>
    canvas.drawImageRect(
      s.image,
      s.source,
      Rect.fromLTRB(
        at.dx + s.box.left * scale,
        at.dy + s.box.top * scale,
        at.dx + s.box.right * scale,
        at.dy + s.box.bottom * scale,
      ),
      spritePaint,
    );
