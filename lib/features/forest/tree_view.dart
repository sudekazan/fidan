import 'package:material_ui/material_ui.dart';

import '../timer/focus_timer.dart';

/// Ağaç çizimi. GEÇİCİ: EK A'daki SVG'ler ve EK B animasyonları
/// "Canlı ağaçlar" adımında bu bileşenin içine gelecek; API aynı kalacak.
class TreeView extends StatelessWidget {
  const TreeView({
    super.key,
    required this.speciesId,
    required this.stage,
    this.withered = false,
    this.size = 140,
  });

  final String speciesId;
  final TreeStage stage;
  final bool withered;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scale = switch (stage) {
      TreeStage.seed => 0.3,
      TreeStage.sapling => 0.5,
      TreeStage.young => 0.75,
      TreeStage.mature => 1.0,
    };
    final color = withered ? const Color(0xFF9A9A8E) : const Color(0xFF4E8F68);
    return SizedBox.square(
      dimension: size,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Icon(Icons.park_rounded, size: size * scale, color: color),
      ),
    );
  }
}
