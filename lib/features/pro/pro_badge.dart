import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../l10n/l10n.dart';

/// Pro özelliklerinin yanındaki küçük "PRO" etiketi.
class ProBadge extends StatelessWidget {
  const ProBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: c.badgeBackground,
        border: Border.all(color: c.badgeBorder),
        borderRadius: BorderRadius.circular(AppRadius.chip),
      ),
      child: Text(
        context.l10n.proBadge,
        style: AppTypography.small.copyWith(
          color: c.text,
          fontSize: 10,
          fontWeight: FontWeight.w800,
          height: 1.3,
        ),
      ),
    );
  }
}
