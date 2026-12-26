import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/settings/settings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/pills.dart';
import '../../../core/widgets/sheet.dart';
import '../../../data/database/app_database.dart';
import '../../../data/repositories/tag_repository.dart';
import '../../../l10n/l10n.dart';
import '../../pro/paywall_screen.dart';
import '../../pro/pro_controller.dart';

/// Etiket seç: listeden seçilince kapanır; en altta "Yeni etiket".
Future<void> showTagPicker(BuildContext context) =>
    showFidanSheet<void>(context, (context) => const _TagPickerSheet());

class _TagPickerSheet extends ConsumerWidget {
  const _TagPickerSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tags = ref.watch(activeTagsProvider).value ?? const [];
    final selected = ref.watch(settingsProvider).tagId;

    void select(String? id) {
      ref
          .read(settingsProvider.notifier)
          .update(ref.read(settingsProvider).copyWith(tagId: () => id));
      Navigator.pop(context);
    }

    return SheetBody(
      title: l10n.chooseTag,
      child: Column(
        children: [
          for (final tag in tags)
            _Row(
              leading: ColorDot(color: tagColors[tag.colorIndex], size: 12),
              label: tag.name,
              selected: tag.id == selected,
              onTap: () => select(tag.id),
            ),
          _Row(
            leading: Icon(Icons.add_rounded, color: context.colors.primary),
            label: l10n.newTag,
            onTap: () async {
              final created = await createTag(context, ref);
              if (created != null && context.mounted) select(created.id);
            },
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.leading,
    required this.label,
    required this.onTap,
    this.selected = false,
  });

  final Widget leading;
  final String label;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      minTileHeight: AppSpacing.minTouch,
      leading: SizedBox(width: 24, child: Center(child: leading)),
      title: Text(label),
      trailing: selected
          ? Icon(Icons.check_rounded, color: context.colors.primary)
          : null,
      selected: selected,
      onTap: onTap,
    );
  }
}

/// Etiket düzenle: isim (en fazla 20), 8 renk, sil. Yeni etiketi döner.
/// Yeni etiket: ücretsiz sürümde 5 etiket dolduysa önce Pro önerilir.
Future<Tag?> createTag(BuildContext context, WidgetRef ref) async {
  final count = ref.read(activeTagsProvider).value?.length ?? 0;
  if (!ref.read(isProProvider) && count >= freeTagLimit) {
    final l10n = context.l10n;
    final offer = ref.read(proVisibleProvider);
    final go = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(
          offer ? l10n.tagLimit(freeTagLimit) : l10n.tagLimitOnly(freeTagLimit),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(offer ? l10n.notNow : l10n.close),
          ),
          if (offer)
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.getPro),
            ),
        ],
      ),
    );
    if (go != true || !context.mounted) return null;
    if (!await showPaywall(context) || !context.mounted) return null;
  }
  return showTagEditor(context);
}

Future<Tag?> showTagEditor(BuildContext context, {Tag? tag}) =>
    showFidanSheet<Tag>(context, (context) => _TagEditor(tag: tag));

class _TagEditor extends ConsumerStatefulWidget {
  const _TagEditor({this.tag});
  final Tag? tag;

  @override
  ConsumerState<_TagEditor> createState() => _TagEditorState();
}

class _TagEditorState extends ConsumerState<_TagEditor> {
  late final _name = TextEditingController(text: widget.tag?.name ?? '');
  late int _color = widget.tag?.colorIndex ?? 0;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool get _valid => _name.text.trim().isNotEmpty;

  Future<void> _save() async {
    final repo = ref.read(tagRepositoryProvider);
    final name = _name.text.trim();
    final tag = widget.tag;
    if (tag == null) {
      final created = await repo.create(name, _color);
      if (mounted) Navigator.pop(context, created);
    } else {
      await repo.rename(tag, name, _color);
      if (mounted) Navigator.pop(context);
    }
  }

  Future<void> _delete() async {
    final tag = widget.tag!;
    final repo = ref.read(tagRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    await repo.setArchived(tag, archived: true);
    final settings = ref.read(settingsProvider);
    if (settings.tagId == tag.id) {
      await ref
          .read(settingsProvider.notifier)
          .update(settings.copyWith(tagId: () => null));
    }
    if (mounted) Navigator.pop(context);
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.tagDeleted),
        duration: const Duration(seconds: 5),
        action: SnackBarAction(
          label: l10n.undo,
          onPressed: () => repo.setArchived(tag, archived: false),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    return SheetBody(
      title: widget.tag == null ? l10n.newTag : l10n.editTag,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _name,
            autofocus: widget.tag == null,
            maxLength: 20,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: l10n.tagName),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AppSpacing.s),
          Text(l10n.tagColor, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: AppSpacing.s),
          Wrap(
            spacing: AppSpacing.xs,
            children: [
              for (var i = 0; i < tagColors.length; i++)
                Semantics(
                  button: true,
                  selected: i == _color,
                  label: '${l10n.tagColor} ${i + 1}',
                  child: InkResponse(
                    onTap: () => setState(() => _color = i),
                    radius: 24,
                    child: SizedBox.square(
                      dimension: AppSpacing.minTouch,
                      child: Center(
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: tagColors[i],
                            shape: BoxShape.circle,
                            border: i == _color
                                ? Border.all(color: c.text, width: 3)
                                : null,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          FilledButton(
            onPressed: _valid ? _save : null,
            child: Text(l10n.save),
          ),
          if (widget.tag != null) ...[
            const SizedBox(height: AppSpacing.s),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: c.error),
              onPressed: _delete,
              child: Text(l10n.deleteTag),
            ),
          ],
        ],
      ),
    );
  }
}
