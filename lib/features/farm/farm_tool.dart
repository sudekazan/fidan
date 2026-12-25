import '../../core/rules/farm_rules.dart';
import 'art/farm_art.dart';

/// Tarlada sürüklenen alet: orak ya da bir tohum.
enum FarmTool {
  sickle(null),
  wheat(Crop.wheat),
  sunflower(Crop.sunflower),
  grape(Crop.grape);

  const FarmTool(this.crop);

  /// Tohumsa ekilecek ürün.
  final Crop? crop;

  static FarmTool seed(Crop crop) => values.firstWhere((t) => t.crop == crop);

  FarmArt get icon => switch (crop) {
    final c? => iconOfCrop(c),
    null => FarmArt.sickle,
  };
}

FarmArt iconOfCrop(Crop crop) => switch (crop) {
  Crop.wheat => FarmArt.iconWheat,
  Crop.sunflower => FarmArt.iconSunflower,
  Crop.grape => FarmArt.iconGrapes,
};
