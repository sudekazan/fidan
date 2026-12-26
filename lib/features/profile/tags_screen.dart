import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/layout.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/cards.dart';
import '../../core/widgets/pills.dart';
import '../../data/repositories/tag_repository.dart';
import '../../l10n/l10n.dart';
import '../timer/sheets/tag_sheets.dart';

/// Etiketlerim: etiketleri listeler; dokununca düzenleme sayfası açılır.
class TagsScreen extends ConsumerWidget {
  const TagsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.colors;
    final tags = ref.watch(activeTagsProvider).value ?? const [];
    return Scaffold(
      backgroundColor: c.background,
      appBar: AppBar(title: Text(l10n.myTags)),
      body: ListView(
        padding: context.pagePadding(
          top: AppSpacing.screen,
          bottom: AppSpacing.screen,
        ),
        children: [
          FidanCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                if (tags.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.l),
                    child: Text(
                      l10n.tagsEmpty,
                      style: AppTypography.body.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                  ),
                for (final tag in tags) ...[
                  ListTile(
                    minTileHeight: AppSpacing.minTouch,
                    leading: SizedBox(
                      width: 24,
                      child: Center(
                        child: ColorDot(
                          color: tagColors[tag.colorIndex],
                          size: 12,
                        ),
                      ),
                    ),
                    title: Text(tag.name),
                    trailing: Icon(
                      Icons.chevron_right_rounded,
                      color: c.textSecondary,
                    ),
                    onTap: () => showTagEditor(context, tag: tag),
                  ),
                  Divider(height: 1, color: c.line),
                ],
                ListTile(
                  minTileHeight: AppSpacing.minTouch,
                  leading: SizedBox(
                    width: 24,
                    child: Icon(Icons.add_rounded, color: c.primary),
                  ),
                  title: Text(l10n.newTag, style: TextStyle(color: c.primary)),
                  onTap: () => createTag(context, ref),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
