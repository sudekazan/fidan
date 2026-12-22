import 'package:material_ui/material_ui.dart';

import '../../features/forest/forest_model.dart';
import '../../l10n/l10n.dart';
import '../format.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Haftanın ilk günü cihazın bölgesinden: 1 = pazartesi … 7 = pazar.
int firstWeekdayOf(BuildContext context) {
  final i = MaterialLocalizations.of(context).firstDayOfWeekIndex;
  return i == 0 ? 7 : i;
}

/// Gün / Hafta / Ay / Yıl seçici ve önceki/sonraki okları
/// (Orman ve İstatistik ekranlarında ortak).
class PeriodSelector extends StatelessWidget {
  const PeriodSelector({
    super.key,
    required this.period,
    required this.now,
    required this.onKind,
    required this.onPeriod,
  });

  final Period period;
  final DateTime now;
  final ValueChanged<PeriodKind> onKind;
  final ValueChanged<Period> onPeriod;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<PeriodKind>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(value: PeriodKind.day, label: Text(l10n.periodDay)),
            ButtonSegment(value: PeriodKind.week, label: Text(l10n.periodWeek)),
            ButtonSegment(
              value: PeriodKind.month,
              label: Text(l10n.periodMonth),
            ),
            ButtonSegment(value: PeriodKind.year, label: Text(l10n.periodYear)),
          ],
          selected: {period.kind},
          onSelectionChanged: (s) => onKind(s.first),
        ),
        const SizedBox(height: AppSpacing.s),
        Row(
          children: [
            IconButton(
              tooltip: l10n.previousPeriod,
              icon: const Icon(Icons.chevron_left_rounded),
              onPressed: () => onPeriod(period.previous),
            ),
            Expanded(
              child: Text(
                formatPeriod(period, locale),
                textAlign: TextAlign.center,
                style: AppTypography.body.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            IconButton(
              tooltip: l10n.nextPeriod,
              icon: const Icon(Icons.chevron_right_rounded),
              onPressed: period.next.start.isAfter(now)
                  ? null
                  : () => onPeriod(period.next),
            ),
          ],
        ),
      ],
    );
  }
}
