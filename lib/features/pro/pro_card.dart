import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/cards.dart';
import '../../l10n/l10n.dart';
import 'paywall_screen.dart';
import 'pro_controller.dart';
import 'purchases.dart';

/// Profildeki Pro kartı (belge 8): Pro değilse ince "Fidan Pro'yu dene",
/// Pro ise abonelik türü ve yenileme tarihi.
class ProCard extends ConsumerWidget {
  const ProCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.colors;
    final s = ref.watch(proProvider);
    final locale = Localizations.localeOf(context).toLanguageTag();

    if (!s.active) {
      return FidanCard(
        padding: EdgeInsets.zero,
        child: ListTile(
          minTileHeight: 64,
          leading: Icon(Icons.workspace_premium_outlined, color: c.coin),
          title: Text(
            l10n.tryPro,
            style: AppTypography.body.copyWith(
              color: c.text,
              fontWeight: FontWeight.w700,
            ),
          ),
          subtitle: Text(
            l10n.tryProBody,
            style: AppTypography.small.copyWith(color: c.textSecondary),
          ),
          trailing: Icon(Icons.chevron_right_rounded, color: c.textSecondary),
          onTap: () => showPaywall(context),
        ),
      );
    }

    final plan = switch (s.kind) {
      PlanKind.monthly => l10n.planMonthly,
      PlanKind.lifetime => l10n.planLifetime,
      _ => l10n.planYearly,
    };
    final date = s.expiresAt == null
        ? null
        : DateFormat.yMMMd(locale).format(s.expiresAt!);
    return FidanCard(
      child: Row(
        children: [
          Icon(Icons.workspace_premium_rounded, color: c.coin),
          const SizedBox(width: AppSpacing.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.proPlanLabel(plan),
                  style: AppTypography.body.copyWith(
                    color: c.text,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  date == null
                      ? l10n.proForever
                      : s.willRenew
                      ? l10n.proRenews(date)
                      : l10n.proEnds(date),
                  style: AppTypography.small.copyWith(color: c.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
