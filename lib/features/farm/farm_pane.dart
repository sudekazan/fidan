import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/pills.dart';
import '../../data/repositories/farm_repository.dart';
import '../../l10n/l10n.dart';
import 'farm_scene.dart';

/// iPad'de zamanlayıcının yanında duran canlı çiftlik. Yalnızca izlenir;
/// dokununca Çiftlik sekmesi açılır.
class FarmPane extends ConsumerWidget {
  const FarmPane({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final farm = ref.watch(farmProvider).value;
    if (farm == null) return const SizedBox();
    void open() => context.go(AppRoutes.farm);
    return GestureDetector(
      excludeFromSemantics: true,
      behavior: HitTestBehavior.opaque,
      onTap: open,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ExcludeSemantics(
            child: IgnorePointer(
              child: ClipRect(
                child: FarmScene(
                  farm: farm,
                  signs: false,
                  night: Theme.of(context).brightness == Brightness.dark,
                ),
              ),
            ),
          ),
          SafeArea(
            minimum: const EdgeInsets.all(AppSpacing.l),
            child: Align(
              alignment: Alignment.bottomRight,
              child: SelectPill(
                leading: Icon(
                  Icons.agriculture_rounded,
                  size: 20,
                  color: context.colors.primary,
                ),
                label: context.l10n.openFarm,
                showChevron: false,
                onTap: open,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
