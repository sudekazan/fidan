import 'package:material_ui/material_ui.dart';

import '../../core/rules/farm_rules.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../l10n/l10n.dart';
import 'art/farm_art.dart';
import 'farm_model.dart';
import 'farm_names.dart';
import 'farm_thing_view.dart';
import 'farm_tool.dart';
import 'farm_work.dart';

/// Orak ve tohumlar. Dokununca seçilir; kutudan tarlaya sürüklenebilir de.
class FarmToolbox extends StatelessWidget {
  const FarmToolbox({
    super.key,
    required this.farm,
    required this.tool,
    required this.onPick,
    required this.onDrag,
    required this.onDragEnd,
    required this.onClose,
  });

  final FarmState farm;
  final FarmTool tool;
  final ValueChanged<FarmTool> onPick;

  /// Alet kutunun dışına, haritaya sürüklendi (ekran noktası).
  final ValueChanged<Offset> onDrag;
  final VoidCallback onDragEnd;
  final VoidCallback onClose;

  bool _enabled(FarmTool t) => switch (t.crop) {
    final crop? => farm.level >= crop.level,
    // Son tarla biçilince de el kalkana kadar orak elde durur.
    null => t == tool || farm.fields.any((f) => f.ready),
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return FarmPanel(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _PanelHeader(
            title: tool == FarmTool.sickle
                ? l10n.farmDragSickle
                : l10n.farmDragSeed,
            onClose: onClose,
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            spacing: AppSpacing.s,
            children: [
              for (final t in FarmTool.values)
                Expanded(
                  child: _ToolButton(
                    tool: t,
                    selected: t == tool,
                    enabled: _enabled(t),
                    onPick: () => onPick(t),
                    onDrag: onDrag,
                    onDragEnd: onDragEnd,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ToolButton extends StatelessWidget {
  const _ToolButton({
    required this.tool,
    required this.selected,
    required this.enabled,
    required this.onPick,
    required this.onDrag,
    required this.onDragEnd,
  });

  final FarmTool tool;
  final bool selected;
  final bool enabled;
  final VoidCallback onPick;
  final ValueChanged<Offset> onDrag;
  final VoidCallback onDragEnd;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final crop = tool.crop;
    final label = crop == null
        ? l10n.farmSickle
        : enabled
        ? l10n.minutes(crop.produce.minutes)
        : l10n.farmRegionLevel(crop.level);
    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      label: crop == null ? label : '${cropName(l10n, crop)}, $label',
      excludeSemantics: true,
      onTap: enabled ? onPick : null,
      child: Listener(
        onPointerDown: enabled ? (_) => onPick() : null,
        // Parmak düğmenin üstünden haritaya çıkınca iş başlar.
        onPointerMove: enabled
            ? (e) {
                if (e.localPosition.dy < -56) onDrag(e.position);
              }
            : null,
        onPointerUp: enabled ? (_) => onDragEnd() : null,
        onPointerCancel: enabled ? (_) => onDragEnd() : null,
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.s),
          decoration: BoxDecoration(
            color: selected ? c.primaryContainer : c.background,
            borderRadius: BorderRadius.circular(AppRadius.button),
            border: Border.all(
              color: selected ? c.primary : c.background,
              width: 2,
            ),
          ),
          child: Column(
            children: [
              SizedBox(
                height: 44,
                child: Opacity(
                  opacity: enabled ? 1 : 0.35,
                  child: FarmIcon(tool.icon),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              FittedBox(
                child: Text(
                  label,
                  style: AppTypography.small.copyWith(
                    color: enabled ? c.text : c.textSecondary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Büyüyen ürün: ne kadar odak birikti, ne kadar kaldı.
class FarmProgressCard extends StatelessWidget {
  const FarmProgressCard({
    super.key,
    required this.farm,
    required this.item,
    required this.onClose,
    this.onFocus,
  });

  final FarmState farm;
  final FarmItem item;

  /// Kalan süre kadar odak başlatır; yoksa düğme görünmez.
  final ValueChanged<int>? onFocus;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final what = Gathering.of(item.thing);
    final produce = what?.produce ?? item.produce;
    final seconds = switch (what) {
      Gathering.milk || Gathering.eggs => farm.nearest(what!),
      _ => item.seconds,
    };
    if (produce == null || seconds == null) return const SizedBox();
    final (name, icon) = switch (what) {
      Gathering.milk => (l10n.farmMilk, FarmArt.iconMilk),
      Gathering.eggs => (l10n.farmEggs, FarmArt.iconEgg),
      Gathering.fruit => (l10n.farmFruit, FarmArt.iconFruit),
      null => (cropName(l10n, item.crop!), iconOfCrop(item.crop!)),
    };
    String count(String name, int n, int tier) =>
        '$name ${l10n.farmOwnedCount(n, animalCapacity(tier))}';
    final done = seconds ~/ 60;
    final left = ((produce.seconds - seconds) / 60).ceil();
    // Odak süreleri 5 dakikalık adımlarla seçilir.
    final session = (left / 5).ceil() * 5;
    return FarmPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _PanelHeader(title: name, onClose: onClose),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.s),
            child: Row(
              children: [
                SizedBox.square(dimension: 52, child: FarmIcon(icon)),
                const SizedBox(width: AppSpacing.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadius.chip),
                        child: LinearProgressIndicator(
                          value: seconds / produce.seconds,
                          minHeight: 8,
                          color: c.primary,
                          backgroundColor: c.line,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        [
                          l10n.farmProgress(done, produce.minutes),
                          ?switch (what) {
                            Gathering.milk => count(
                              l10n.farmCow,
                              farm.cows.length,
                              farm.barnTier,
                            ),
                            Gathering.eggs => count(
                              l10n.farmHen,
                              farm.hens.length,
                              farm.coopTier,
                            ),
                            _ => null,
                          },
                        ].join(' · '),
                        style: AppTypography.small.copyWith(
                          color: c.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        l10n.farmFocusMore(left),
                        style: AppTypography.body.copyWith(color: c.text),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (onFocus case final start?)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.s),
              child: FilledButton(
                onPressed: () => start(session),
                child: Text(l10n.farmFocusFor(session)),
              ),
            ),
        ],
      ),
    );
  }
}

class _PanelHeader extends StatelessWidget {
  const _PanelHeader({required this.title, required this.onClose});
  final String title;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      children: [
        const SizedBox(width: AppSpacing.s),
        Expanded(
          child: Text(
            title,
            style: AppTypography.body.copyWith(
              color: c.text,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        IconButton(
          tooltip: context.l10n.farmClose,
          onPressed: onClose,
          icon: Icon(Icons.close_rounded, color: c.textSecondary),
        ),
      ],
    );
  }
}

/// Haritanın üstündeki düğme: simge ve altında ne yaptığı.
class FarmLabelButton extends StatelessWidget {
  const FarmLabelButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.color,
    this.filled = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final Color? color;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final ink = onPressed == null
        ? c.textSecondary
        : filled
        ? c.onPrimary
        : color ?? c.text;
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        enabled: onPressed != null,
        child: Material(
          color: onPressed == null
              ? c.line
              : filled
              ? c.primary
              : c.surface,
          borderRadius: BorderRadius.circular(AppRadius.button),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: 56,
                minHeight: AppSpacing.minTouch,
                maxWidth: 104,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s,
                  vertical: AppSpacing.xs,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, color: ink, size: 22),
                    // Ekran okuyucu adı ipucundan alır; iki kez okunmasın.
                    ExcludeSemantics(
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: AppTypography.small.copyWith(
                          color: ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class FarmRoundButton extends StatelessWidget {
  const FarmRoundButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.color,
    this.filled = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Color? color;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return IconButton.filled(
      style: IconButton.styleFrom(
        backgroundColor: filled ? c.primary : c.surface,
        foregroundColor: filled ? c.onPrimary : color ?? c.text,
        disabledBackgroundColor: c.line,
        disabledForegroundColor: c.textSecondary,
        minimumSize: const Size.square(AppSpacing.minTouch),
      ),
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon),
    );
  }
}

/// Haritanın üstünde duran kutu.
class FarmPanel extends StatelessWidget {
  const FarmPanel({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    // iPad'de haritayı boydan boya kapatmasın.
    constraints: const BoxConstraints(maxWidth: 560),
    child: Material(
      color: context.colors.surface,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: Padding(padding: const EdgeInsets.all(AppSpacing.s), child: child),
    ),
  );
}
