import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/sheet.dart';
import '../../../l10n/l10n.dart';

/// Vazgeç onayı. Ağaç kurutulacaksa true döner.
Future<bool> confirmGiveUp(BuildContext context) async {
  final result = await showFidanSheet<bool>(context, (context) {
    final l10n = context.l10n;
    return SheetBody(
      title: l10n.giveUpTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilledButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.giveUpKeep),
          ),
          const SizedBox(height: AppSpacing.s),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: context.colors.error),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.giveUpConfirm),
          ),
        ],
      ),
    );
  });
  return result ?? false;
}
