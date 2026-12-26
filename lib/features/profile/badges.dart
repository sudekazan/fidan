import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/rules/game_rules.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sheet.dart';
import '../../l10n/l10n.dart';
import 'names.dart';

/// Rozet görseli: daire içinde ikon (Sude onayladı, belgede çizim yok).
IconData badgeIcon(BadgeId id) => switch (id) {
  BadgeId.firstTree => Icons.eco_rounded,
  BadgeId.earlyBird => Icons.wb_twilight_rounded,
  BadgeId.nightOwl => Icons.nightlight_round,
  BadgeId.streak3 => Icons.local_fire_department_rounded,
  BadgeId.streak7 => Icons.date_range_rounded,
  BadgeId.streak30 => Icons.calendar_month_rounded,
  BadgeId.streak100 => Icons.workspace_premium_rounded,
  BadgeId.marathon => Icons.directions_run_rounded,
  BadgeId.fullCycle => Icons.autorenew_rounded,
  BadgeId.loyal => Icons.favorite_rounded,
  BadgeId.hours10 => Icons.schedule_rounded,
  BadgeId.hours100 => Icons.hourglass_bottom_rounded,
  BadgeId.grove => Icons.agriculture_rounded,
  BadgeId.collector => Icons.park_rounded,
};

String badgeHowTo(AppLocalizations l10n, BadgeId id) => switch (id) {
  BadgeId.firstTree => l10n.badgeHowFirstTree,
  BadgeId.earlyBird => l10n.badgeHowEarlyBird,
  BadgeId.nightOwl => l10n.badgeHowNightOwl,
  BadgeId.streak3 => l10n.badgeHowStreak3,
  BadgeId.streak7 => l10n.badgeHowStreak7,
  BadgeId.streak30 => l10n.badgeHowStreak30,
  BadgeId.streak100 => l10n.badgeHowStreak100,
  BadgeId.marathon => l10n.badgeHowMarathon,
  BadgeId.fullCycle => l10n.badgeHowFullCycle,
  BadgeId.loyal => l10n.badgeHowLoyal,
  BadgeId.hours10 => l10n.badgeHowHours10,
  BadgeId.hours100 => l10n.badgeHowHours100,
  BadgeId.grove => l10n.badgeHowGrove,
  BadgeId.collector => l10n.badgeHowCollector,
};

/// Rozet dairesi: kazanılan altın zeminli, kazanılmayan soluk ve kilitli.
class BadgeMedal extends StatelessWidget {
  const BadgeMedal({
    super.key,
    required this.id,
    required this.earned,
    this.size = 64,
  });

  final BadgeId id;
  final bool earned;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: earned ? c.badgeBackground : c.background,
        border: Border.all(color: earned ? c.badgeBorder : c.line, width: 2),
      ),
      child: Icon(
        earned ? badgeIcon(id) : Icons.lock_rounded,
        size: size * 0.46,
        color: earned ? c.breakColor : c.textSecondary.withValues(alpha: 0.6),
      ),
    );
  }
}

/// Izgaradaki rozet: daire ve ad. Dokununca detay açılır.
class BadgeTile extends StatelessWidget {
  const BadgeTile({super.key, required this.id, this.earnedAt});

  final BadgeId id;
  final DateTime? earnedAt;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final earned = earnedAt != null;
    final name = badgeName(l10n, id);
    return Semantics(
      button: true,
      label: earned ? l10n.badgeEarnedA11y(name) : l10n.badgeLockedA11y(name),
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.card),
        onTap: () => showBadgeDetail(context, id, earnedAt),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
          child: Column(
            children: [
              BadgeMedal(id: id, earned: earned),
              const SizedBox(height: AppSpacing.s),
              Text(
                name,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.small.copyWith(
                  color: earned ? c.text : c.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Rozet detayı: görsel, ad, nasıl kazanılır, kazanılma tarihi.
Future<void> showBadgeDetail(
  BuildContext context,
  BadgeId id,
  DateTime? earnedAt,
) {
  return showFidanSheet<void>(context, (context) {
    final l10n = context.l10n;
    final c = context.colors;
    final locale = Localizations.localeOf(context).toLanguageTag();
    return SheetBody(
      title: badgeName(l10n, id),
      child: Column(
        children: [
          BadgeMedal(id: id, earned: earnedAt != null, size: 96),
          const SizedBox(height: AppSpacing.l),
          Text(
            badgeHowTo(l10n, id),
            textAlign: TextAlign.center,
            style: AppTypography.body.copyWith(color: c.text),
          ),
          const SizedBox(height: AppSpacing.s),
          Text(
            earnedAt == null
                ? l10n.badgeNotEarned
                : l10n.badgeEarnedOn(
                    DateFormat.yMMMMd(locale).format(earnedAt.toLocal()),
                  ),
            textAlign: TextAlign.center,
            style: AppTypography.small.copyWith(color: c.textSecondary),
          ),
        ],
      ),
    );
  });
}
