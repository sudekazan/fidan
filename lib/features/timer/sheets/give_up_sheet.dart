import 'package:material_ui/material_ui.dart';

import '../../../core/rules/game_rules.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/sheet.dart';
import '../../../l10n/l10n.dart';

/// Süren seansı bırakırken seçilenler.
enum EndChoice { keepGoing, finish, giveUp }

/// Geri sayımda "Erken bitir": geçen süre sayılsın mı, silinsin mi?
Future<EndChoice> askEndEarly(BuildContext context, Duration elapsed) async {
  final counts = elapsed >= minOpenFocus;
  final choice = await showFidanSheet<EndChoice>(context, (context) {
    final l10n = context.l10n;
    final c = context.colors;
    void choose(EndChoice v) => Navigator.pop(context, v);
    return SheetBody(
      title: l10n.endEarlyQuestion,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s,
        children: [
          Text(
            counts
                ? l10n.endEarlyCounts(elapsed.inMinutes)
                : l10n.endEarlyShort,
            style: AppTypography.body.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: AppSpacing.s),
          FilledButton(
            onPressed: () => choose(EndChoice.keepGoing),
            child: Text(l10n.giveUpKeep),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: c.primaryContainer,
              foregroundColor: c.primary,
            ),
            onPressed: () => choose(EndChoice.finish),
            child: Text(l10n.endEarlySave),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: c.error),
            onPressed: () => choose(EndChoice.giveUp),
            child: Text(l10n.giveUpUnsaved),
          ),
        ],
      ),
    );
  });
  return choice ?? EndChoice.keepGoing;
}

/// Kronometrede vazgeç onayı ("Bitir" zaten ekranda). Vazgeçildiyse true.
Future<bool> confirmGiveUp(BuildContext context) async {
  final result = await showFidanSheet<bool>(context, (context) {
    final l10n = context.l10n;
    return SheetBody(
      title: l10n.giveUpQuestion,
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
            child: Text(l10n.giveUp),
          ),
        ],
      ),
    );
  });
  return result ?? false;
}
