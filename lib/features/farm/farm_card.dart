import 'package:material_ui/material_ui.dart';

import 'farm_model.dart';
import 'farm_scene.dart';

/// Köşeleri yuvarlak kartta canlı ama dokunulmaz çiftlik (tanıtım ve Pro).
class FarmCard extends StatelessWidget {
  const FarmCard({super.key, required this.farm, this.calm = true});

  final FarmState farm;

  /// Hazır ürünlerin balonu ve hareketi yok; saniyede 30 kare.
  final bool calm;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: IgnorePointer(
        child: FarmScene(
          farm: farm,
          calm: calm,
          signs: false,
          night: Theme.of(context).brightness == Brightness.dark,
        ),
      ),
    ),
  );
}
