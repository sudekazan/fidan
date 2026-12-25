import '../../core/rules/farm_rules.dart';
import '../../l10n/l10n.dart';
import '../forest/species.dart';
import 'farm_model.dart';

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

String regionName(AppLocalizations l10n, FarmRegion region) => switch (region) {
  FarmRegion.home => l10n.farmPreview,
  FarmRegion.leftMeadow => l10n.farmRegionLeftMeadow,
  FarmRegion.rightMeadow => l10n.farmRegionRightMeadow,
  FarmRegion.forestEdge => l10n.farmRegionForestEdge,
  FarmRegion.deepForest => l10n.farmRegionDeepForest,
  FarmRegion.farBank => l10n.farmRegionFarBank,
};
