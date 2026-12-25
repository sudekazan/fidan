import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/rules/farm_rules.dart';
import '../forest/art/art.dart';
import '../forest/art/tree_art.dart';
import 'art/farm_art.dart';
import 'art/farm_art_data.g.dart';

/// Süsün ya da ağacın küçük resmi (dükkân ve depo).
class FarmThingView extends StatelessWidget {
  const FarmThingView({super.key, required this.thing, this.species});
  final FarmThing thing;
  final String? species;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.infinite, painter: _ThingPainter(thing, species));
}

class _ThingPainter extends CustomPainter {
  const _ThingPainter(this.thing, this.species);
  final FarmThing thing;
  final String? species;

  @override
  void paint(Canvas canvas, Size size) {
    const still = ArtStyle(animate: false);
    if (species != null) {
      _fit(canvas, size, artViewBox);
      paintArt(canvas, matureArt(species!), still);
      canvas.restore();
      return;
    }
    final base = farmArt[FarmArt.values.byName(thing.name)]!;
    // Kanatlar ve su ayrı çizimdir; kutu onları da kapsar.
    final box = switch (thing) {
      FarmThing.windmill => const Rect.fromLTRB(-52, -122, 52, 18),
      FarmThing.fountain => const Rect.fromLTRB(-40, -56, 42, 24),
      _ => base.box,
    };
    _fit(canvas, size, box);
    paintArt(canvas, base.art, still);
    if (thing == FarmThing.fountain) {
      paintArt(canvas, farmArt[FarmArt.fountainJets]!.art, still);
    }
    if (thing == FarmThing.windmill) {
      canvas
        ..translate(0, -68)
        ..rotate(0.38);
      paintArt(canvas, farmArt[FarmArt.windmillSail]!.art, still);
    }
    canvas.restore();
  }

  void _fit(Canvas canvas, Size size, Rect box) {
    final scale = math.min(size.width / box.width, size.height / box.height);
    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2)
      ..scale(math.min(scale, 1.6))
      ..translate(-box.center.dx, -box.center.dy);
  }

  @override
  bool shouldRepaint(_ThingPainter old) =>
      old.thing != thing || old.species != species;
}

/// Ürün ya da alet simgesi.
class FarmIcon extends StatelessWidget {
  const FarmIcon(this.icon, {super.key});
  final FarmArt icon;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.infinite, painter: _IconPainter(icon));
}

class _IconPainter extends CustomPainter {
  const _IconPainter(this.icon);
  final FarmArt icon;

  @override
  void paint(Canvas canvas, Size size) {
    final drawing = farmArt[icon]!;
    final box = drawing.box;
    canvas
      ..translate(size.width / 2, size.height / 2)
      ..scale(math.min(size.width / box.width, size.height / box.height))
      ..translate(-box.center.dx, -box.center.dy)
      // Haritadaki balonda olduğu gibi yalnızca kutunun içi görünür.
      ..clipRect(box);
    paintArt(canvas, drawing.art, const ArtStyle(animate: false));
  }

  @override
  bool shouldRepaint(_IconPainter old) => old.icon != icon;
}
