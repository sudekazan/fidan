import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/wheel_sheet.dart';
import '../../../l10n/l10n.dart';

/// Özel odak süresi: 5–120 dk, 5'er dakika. Seçilen dakikayı döner.
Future<int?> pickFocusMinutes(BuildContext context, int current) {
  final l10n = context.l10n;
  final values = [for (var m = 5; m <= 120; m += 5) m];
  return pickFromWheel(
    context,
    title: l10n.focusDuration,
    values: values,
    current: values.contains(current) ? current : 25,
    label: l10n.minutes,
    buttonLabel: l10n.setMinutes,
  );
}
