import 'package:material_ui/material_ui.dart';

import '../../core/layout.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../l10n/l10n.dart';
import 'farm_names.dart';
import 'farm_outlook.dart';
import 'farm_thing_view.dart';

/// Ürün listesi kartı: başlık, satırlar ve istenirse altında bir açıklama.
class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.title,
    required this.rows,
    this.footer,
  });
  final String title;
  final List<Widget> rows;
  final Widget? footer;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.m,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              style: AppTypography.body.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          ...rows,
          ?footer,
        ],
      ),
    ),
  );
}

/// Bir ürün: hazırsa sağında [ready], değilse çubuk ve kalan süre.
class ProductRow extends StatelessWidget {
  const ProductRow(this.item, {super.key, required this.ready});
  final ProductOutlook item;

  /// Hazır ürünün sağındaki yazı ("Hazır olur", "+3 coin").
  final String ready;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final done = item.ready > 0;
    final total = item.product.produce;
    final name = productName(l10n, item.product);
    final status = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (done) ...[
          Icon(Icons.check_circle_rounded, size: 18, color: c.primary),
          const SizedBox(width: AppSpacing.xs),
        ],
        Flexible(
          child: Text(
            done ? ready : l10n.focusWillNeed(item.minutesLeft),
            style: AppTypography.small.copyWith(
              color: done ? c.primary : c.textSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
    return MergeSemantics(
      child: Row(
        children: [
          SizedBox.square(dimension: 36, child: FarmIcon(item.product.icon)),
          const SizedBox(width: AppSpacing.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.ready > 1 ? '$name ×${item.ready}' : name,
                  style: AppTypography.body.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (!done) ...[
                  const SizedBox(height: AppSpacing.xs),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.chip),
                    child: LinearProgressIndicator(
                      value: (item.nearest ?? 0) / total.seconds,
                      minHeight: 6,
                      color: c.primary,
                      backgroundColor: c.line,
                    ),
                  ),
                ],
                // Büyük yazıda yanına sığmaz, altına iner.
                if (context.bigText) status,
              ],
            ),
          ),
          if (!context.bigText) ...[
            const SizedBox(width: AppSpacing.m),
            status,
          ],
        ],
      ),
    );
  }
}

/// Çiftlikte yapılacak bir iş olduğunu söyler; dokununca oraya götürür.
class FarmNudge extends StatelessWidget {
  const FarmNudge({
    super.key,
    required this.text,
    required this.icon,
    required this.onTap,
  });
  final String text;
  final Widget icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      child: Material(
        color: c.badgeBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: BorderSide(color: c.badgeBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.l),
            child: Row(
              children: [
                SizedBox.square(dimension: 32, child: icon),
                const SizedBox(width: AppSpacing.m),
                Expanded(
                  child: Text(
                    text,
                    style: AppTypography.small.copyWith(color: c.text),
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: c.textSecondary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
