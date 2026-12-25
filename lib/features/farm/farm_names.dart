import '../../core/rules/farm_rules.dart';
import '../../l10n/l10n.dart';
import '../forest/species.dart';
import 'farm_model.dart';
import 'farm_outlook.dart';

String decorName(AppLocalizations l10n, FarmThing decor) => switch (decor) {
  FarmThing.path => l10n.farmDecorPath,
  FarmThing.fence => l10n.farmDecorFence,
  FarmThing.flowerBed => l10n.farmDecorFlowerBed,
  FarmThing.bench => l10n.farmDecorBench,
  FarmThing.lantern => l10n.farmDecorLantern,
  FarmThing.scarecrow => l10n.farmDecorScarecrow,
  FarmThing.well => l10n.farmDecorWell,
  FarmThing.fountain => l10n.farmDecorFountain,
  FarmThing.windmill => l10n.farmDecorWindmill,
  _ => decor.name,
};

/// Depoya kaldırılabilen nesnenin adı: ağaç ya da süs.
String storedName(AppLocalizations l10n, FarmItem item) => item.species == null
    ? decorName(l10n, item.thing)
    : speciesName(l10n, item.species!);

/// Dükkândaki satırın adı; binanın sonraki katları "Daha büyük ahır" olur.
String offerName(AppLocalizations l10n, FarmOffer o) => switch (o.kind) {
  OfferKind.field => l10n.farmField,
  OfferKind.hen => l10n.farmHen,
  OfferKind.cow => l10n.farmCow,
  OfferKind.coop => o.number == 1 ? l10n.farmCoop : l10n.farmCoopBigger,
  OfferKind.barn => o.number == 1 ? l10n.farmBarn : l10n.farmBarnBigger,
  OfferKind.tree => speciesName(l10n, o.species!),
};

String cropName(AppLocalizations l10n, Crop crop) => switch (crop) {
  Crop.wheat => l10n.farmCropWheat,
  Crop.sunflower => l10n.farmCropSunflower,
  Crop.grape => l10n.farmCropGrape,
};

String productName(AppLocalizations l10n, FarmProduct p) => switch (p) {
  FarmProduct.eggs => l10n.farmEggs,
  FarmProduct.milk => l10n.farmMilk,
  FarmProduct.fruit => l10n.farmFruit,
  _ => cropName(l10n, p.crop!),
};

String zoneName(AppLocalizations l10n, FarmZone zone) => switch (zone) {
  FarmZone.home => l10n.farmPreview,
  FarmZone.leftMeadow => l10n.farmRegionLeftMeadow,
  FarmZone.rightMeadow => l10n.farmRegionRightMeadow,
  FarmZone.upperMeadow => l10n.farmRegionUpper,
  FarmZone.topMeadow => l10n.farmRegionTop,
  FarmZone.farBank => l10n.farmRegionFarBank,
};
