import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/rules/farm_rules.dart';
import '../forest/art/art.dart';
import '../forest/art/tree_art.dart';
import 'art/farm_art.dart';
import 'art/farm_art_data.g.dart';
import 'art/farm_palette.dart';
import 'farm_ground.dart';
import 'farm_layout.dart';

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

  CustomPainter get painter => _IconPainter(icon);

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.infinite, painter: painter);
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

/// Dükkândaki tarla, hayvan, bina ya da ağacın küçük resmi.
class FarmOfferView extends StatelessWidget {
  const FarmOfferView({super.key, required this.kind, this.species});
  final OfferKind kind;
  final String? species;

  CustomPainter get painter => _OfferPainter(kind);

  @override
  Widget build(BuildContext context) => kind == OfferKind.tree
      ? FarmThingView(thing: FarmThing.tree, species: species)
      : CustomPaint(size: Size.infinite, painter: painter);
}

class _OfferPainter extends CustomPainter {
  const _OfferPainter(this.kind);
  final OfferKind kind;

  static const _wheat = [
    (0.25, 0.25),
    (0.75, 0.25),
    (0.25, 0.75),
    (0.5, 0.5),
    (0.75, 0.75),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final box = switch (kind) {
      OfferKind.field => const Rect.fromLTRB(-48, -52, 48, 34),
      OfferKind.hen => const Rect.fromLTRB(-23, -42, 21, 4),
      OfferKind.cow => const Rect.fromLTRB(-54, -64, 42, 6),
      OfferKind.coop => farmArt[FarmArt.coop]!.box,
      _ => const Rect.fromLTRB(-90, -120, 60, 22),
    };
    final scale = math.min(size.width / box.width, size.height / box.height);
    canvas
      ..translate(size.width / 2, size.height / 2)
      ..scale(scale)
      ..translate(-box.center.dx, -box.center.dy);
    void part(FarmArt art, [Offset at = Offset.zero, double scale = 1]) {
      canvas
        ..save()
        ..translate(at.dx, at.dy)
        ..scale(scale);
      paintArt(canvas, farmArt[art]!.art, const ArtStyle(animate: false));
      canvas.restore();
    }

    switch (kind) {
      case OfferKind.field:
        FarmGround(canvas).soil(Offset.zero);
        final half = FarmLayout.halfOf(FarmThing.field) * 0.94;
        for (final (a, b) in _wheat) {
          part(
            FarmArt.wheatRipe,
            FarmLayout.inDiamond(Offset.zero, half, a, b),
            0.8,
          );
        }
      case OfferKind.hen:
        part(FarmArt.henLeg, const Offset(-2, -6));
        part(FarmArt.henLeg, const Offset(4, -6));
        // Beyaz tavuk açık renkli kartta kayboluyor.
        part(FarmArt.henBrown);
      case OfferKind.cow:
        part(FarmArt.cowTail, const Offset(27, -32));
        part(FarmArt.cowLegFar, const Offset(-15, -14));
        part(FarmArt.cowLegFar, const Offset(22, -14));
        part(FarmArt.cowLegNear, const Offset(-7, -14));
        part(FarmArt.cowLegNear, const Offset(14, -14));
        part(FarmArt.cowBody);
        part(FarmArt.cowHead);
      case OfferKind.coop:
        part(FarmArt.coop);
      case OfferKind.barn || OfferKind.tree:
        part(FarmArt.silo, const Offset(-64, -34));
        part(FarmArt.barn);
    }
  }

  @override
  bool shouldRepaint(_OfferPainter old) => old.kind != kind;
}

/// Satılık arazi: açık çimen ve tabela.
class FarmLandView extends StatelessWidget {
  const FarmLandView({super.key});

  @override
  Widget build(BuildContext context) =>
      const CustomPaint(size: Size.infinite, painter: _LandPainter());
}

class _LandPainter extends CustomPainter {
  const _LandPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const box = Rect.fromLTRB(-46, -50, 46, 25);
    canvas
      ..translate(size.width / 2, size.height / 2)
      ..scale(math.min(size.width / box.width, size.height / box.height))
      ..translate(-box.center.dx, -box.center.dy)
      ..drawPath(
        FarmLayout.diamond(Offset.zero, const Size(46, 25)),
        Paint()..color = FarmPalette.wildNext,
      );
    FarmGround(canvas).sign(Offset.zero);
  }

  @override
  bool shouldRepaint(_LandPainter old) => false;
}
