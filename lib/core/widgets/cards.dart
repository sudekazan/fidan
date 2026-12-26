import 'package:material_ui/material_ui.dart';

import '../layout.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';

/// Beyaz kart: 1 px kenar, köşe 20.
class FidanCard extends StatelessWidget {
  const FidanCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.l),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // Material: içindeki ListTile'ların dokunma efekti görünsün.
    return Material(
      color: c.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: BorderSide(color: c.line),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

/// Yan yana, eşit boyda kartlar; büyük yazıda alt alta dizilir.
class StatRow extends StatelessWidget {
  const StatRow({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => context.bigText
      ? Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.cardGap,
          children: children,
        )
      : IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.cardGap,
            children: [for (final c in children) Expanded(child: c)],
          ),
        );
}

/// Özet kartı: büyük değer, altında açıklama. Satırda eşit genişlik alır.
class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.value,
    required this.label,
    this.detail,
  });

  final String value;
  final String label;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return FidanCard(
      padding: const EdgeInsets.all(AppSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value, style: AppTypography.titleMedium),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            label,
            style: AppTypography.small.copyWith(color: c.textSecondary),
          ),
          if (detail != null)
            Text(
              detail!,
              style: AppTypography.small.copyWith(color: c.textSecondary),
            ),
        ],
      ),
    );
  }
}
