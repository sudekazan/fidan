import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/sheet.dart';
import '../../../l10n/l10n.dart';

/// Özel odak süresi: 5–120 dk, 5'er dakika. Seçilen dakikayı döner.
Future<int?> pickFocusMinutes(BuildContext context, int current) {
  return showFidanSheet<int>(
    context,
    (context) => _DurationSheet(initial: current),
  );
}

class _DurationSheet extends StatefulWidget {
  const _DurationSheet({required this.initial});
  final int initial;

  @override
  State<_DurationSheet> createState() => _DurationSheetState();
}

class _DurationSheetState extends State<_DurationSheet> {
  static final _values = [for (var m = 5; m <= 120; m += 5) m];
  late int _index;
  late final FixedExtentScrollController _controller;

  @override
  void initState() {
    super.initState();
    final i = _values.indexOf(widget.initial);
    _index = i < 0 ? _values.indexOf(25) : i;
    _controller = FixedExtentScrollController(initialItem: _index);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    return SheetBody(
      title: l10n.focusDuration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 200,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: c.primaryContainer,
                    borderRadius: BorderRadius.circular(AppRadius.button),
                  ),
                ),
                ListWheelScrollView.useDelegate(
                  controller: _controller,
                  itemExtent: 48,
                  physics: const FixedExtentScrollPhysics(),
                  onSelectedItemChanged: (i) => setState(() => _index = i),
                  childDelegate: ListWheelChildBuilderDelegate(
                    childCount: _values.length,
                    builder: (context, i) => Center(
                      child: Text(
                        l10n.minutes(_values[i]),
                        style: AppTypography.titleMedium.copyWith(
                          color: i == _index ? c.text : c.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          FilledButton(
            onPressed: () => Navigator.pop(context, _values[_index]),
            child: Text(l10n.setMinutes(_values[_index])),
          ),
        ],
      ),
    );
  }
}
