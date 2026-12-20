import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/rules/game_rules.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/pills.dart';
import '../../core/widgets/sheet.dart';
import '../../data/repositories/forest_repository.dart';
import '../../data/repositories/tag_repository.dart';
import '../../l10n/l10n.dart';
import 'species.dart';

/// Seans detayı: tarih, saat, süre, etiket. Kuru ağaçta 20 coin'e temizle.
Future<void> showSessionDetail(BuildContext context, ForestTree tree) =>
    showFidanSheet(context, (_) => _SessionDetailSheet(tree: tree));

class _SessionDetailSheet extends ConsumerWidget {
  const _SessionDetailSheet({required this.tree});
  final ForestTree tree;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.colors;
    final s = tree.session;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final ml = MaterialLocalizations.of(context);
    final use24 = MediaQuery.alwaysUse24HourFormatOf(context);
    String time(DateTime t) => ml.formatTimeOfDay(
      TimeOfDay.fromDateTime(t),
      alwaysUse24HourFormat: use24,
    );
    final tags = ref.watch(allTagsProvider).value ?? const [];
    final tag = tags.where((t) => t.id == s.tagId).firstOrNull;
    final end =
        s.endedAt ?? s.startedAt.add(Duration(seconds: s.actualSeconds));

    Widget row(IconData icon, Widget child) => Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
      child: Row(
        children: [
          Icon(icon, size: 20, color: c.textSecondary),
          const SizedBox(width: AppSpacing.m),
          Expanded(child: child),
        ],
      ),
    );

    return SheetBody(
      title: tree.withered ? l10n.witheredTree : speciesName(l10n, s.speciesId),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          row(
            Icons.calendar_today_rounded,
            Text(
              DateFormat.yMMMEd(locale).format(s.startedAt),
              style: AppTypography.body,
            ),
          ),
          row(
            Icons.schedule_rounded,
            Text(
              '${time(s.startedAt)} – ${time(end)}',
              style: AppTypography.body,
            ),
          ),
          row(
            Icons.timer_outlined,
            Text(
              formatMinutes(l10n, s.actualSeconds ~/ 60),
              style: AppTypography.body,
            ),
          ),
          row(
            Icons.label_outline_rounded,
            Row(
              children: [
                if (tag != null) ...[
                  ColorDot(color: tagColors[tag.colorIndex]),
                  const SizedBox(width: AppSpacing.s),
                ],
                Text(tag?.name ?? l10n.noTag, style: AppTypography.body),
              ],
            ),
          ),
          if (tree.withered) ...[
            const SizedBox(height: AppSpacing.l),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(48, 52)),
              onPressed: () => _clear(context, ref),
              child: Text(l10n.clearFor(clearWitheredCost)),
            ),
            const SizedBox(height: AppSpacing.s),
            Text(
              l10n.clearHint,
              textAlign: TextAlign.center,
              style: AppTypography.small.copyWith(color: c.textSecondary),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _clear(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final result = await ref
        .read(forestRepositoryProvider)
        .clearWithered(tree.session.id);
    if (result == ClearResult.cleared) {
      navigator.pop();
    } else {
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.clearNotEnough(clearWitheredCost)),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}
