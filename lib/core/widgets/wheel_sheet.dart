import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';
import 'sheet.dart';

/// Tekerlekli seçici alt sayfası: [values] içinden birini seçtirir.
Future<int?> pickFromWheel(
  BuildContext context, {
  required String title,
  required List<int> values,
  required int current,
  required String Function(int value) label,
  String Function(int value)? buttonLabel,
}) {
  return showFidanSheet<int>(
    context,
    (context) => _WheelSheet(
      title: title,
      values: values,
      initial: current,
      label: label,
      buttonLabel: buttonLabel,
    ),
  );
}

class _WheelSheet extends StatefulWidget {
  const _WheelSheet({
    required this.title,
    required this.values,
    required this.initial,
    required this.label,
    this.buttonLabel,
  });

  final String title;
  final List<int> values;
  final int initial;
  final String Function(int) label;
  final String Function(int)? buttonLabel;

  @override
  State<_WheelSheet> createState() => _WheelSheetState();
}

class _WheelSheetState extends State<_WheelSheet> {
  late int _index;
  late final FixedExtentScrollController _controller;

  @override
  void initState() {
    super.initState();
    final i = widget.values.indexOf(widget.initial);
    _index = i < 0 ? 0 : i;
    _controller = FixedExtentScrollController(initialItem: _index);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final value = widget.values[_index];
    return SheetBody(
      title: widget.title,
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
                    childCount: widget.values.length,
                    builder: (context, i) => Center(
                      child: Text(
                        widget.label(widget.values[i]),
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
            onPressed: () => Navigator.pop(context, value),
            child: Text(widget.buttonLabel?.call(value) ?? context.l10n.save),
          ),
        ],
      ),
    );
  }
}
