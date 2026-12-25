import 'dart:ui' show FramePhase, FrameTiming;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/rules/farm_rules.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/pills.dart';
import '../../l10n/l10n.dart';
import 'farm_editing.dart';
import 'farm_layout.dart';
import 'farm_model.dart';
import 'farm_names.dart';
import 'farm_samples.dart';
import 'farm_scene.dart';
import 'farm_sheets.dart';
import 'farm_thing_view.dart';

/// Harita denemesi (çiftlik planı 7, 1. adım). Yalnızca geliştirme ve
/// profil derlemesinde Ayarlar'dan açılır; örnek çiftlikleri gösterir.
/// Yapılan değişiklikler kaydedilmez.
class FarmPreviewScreen extends StatefulWidget {
  const FarmPreviewScreen({super.key});

  @override
  State<FarmPreviewScreen> createState() => _FarmPreviewScreenState();
}

class _FarmPreviewScreenState extends State<FarmPreviewScreen> {
  final _scene = GlobalKey<FarmSceneState>();
  var _sample = FarmSample.middle;
  late var _farm = sampleFarm(_sample);
  var _editing = false;

  /// Yeri seçilen nesne; [_buying] ise henüz satın alınmadı.
  FarmItem? _draft;
  var _buying = false;

  void _show(FarmSample sample) => setState(() {
    _sample = sample;
    _farm = sampleFarm(sample);
    _drop();
  });

  void _drop() {
    _draft = null;
    _buying = false;
  }

  /// Yer uygunsa kaydeder; değilse nesne eski yerinde kalır.
  void _keep() {
    final draft = _draft;
    if (draft != null && _farm.fits(draft)) {
      _farm = _buying ? _farm.buy(draft) : _farm.put(draft);
    }
    _drop();
  }

  void _pick(FarmItem item) => setState(() {
    // Alınmakta olan süs önce onaylanır ya da bırakılır.
    if (_buying) return;
    _keep();
    _editing = true;
    _draft = item;
  });

  void _confirm() => setState(() {
    final draft = _draft!;
    final again =
        _buying &&
        (draft.thing == FarmThing.path || draft.thing == FarmThing.fence);
    _keep();
    // Yol ve çit parça parça döşenir: sıradaki parça hemen gelir.
    if (again && _farm.canAfford(draft.thing)) {
      final next = _farm.newItem(draft.thing);
      _draft = _farm.placeNear(
        draft.flipped ? next.flip() : next,
        FarmLayout.center(draft),
      );
      _buying = _draft != null;
    }
  });

  void _finish() => setState(() {
    if (_buying) _drop();
    _keep();
    _editing = false;
  });

  void _store() => setState(() {
    _farm = _farm.store(_draft!);
    _drop();
  });

  /// Depodaki ya da yeni bir nesneyi ekranın ortasına getirir.
  void _bring(FarmItem item, {bool buying = false}) {
    final placed = _farm.placeNear(item, _scene.currentState!.viewCenter);
    if (placed == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.farmNoRoom)));
      return;
    }
    setState(() {
      if (!_buying) _keep();
      _editing = true;
      _draft = placed;
      _buying = buying;
    });
  }

  Future<void> _shop() async {
    setState(() {
      if (_buying) _drop();
      _keep();
    });
    final decor = await showDecorSheet(context, _farm);
    if (decor != null && mounted) _bring(_farm.newItem(decor), buying: true);
  }

  Future<void> _openRegion(FarmRegion region) async {
    if (_draft != null) return;
    if (await showRegionSheet(context, _farm, region) && mounted) {
      setState(() => _farm = _farm.open(region));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          FarmScene(
            key: _scene,
            farm: _farm,
            night: Theme.of(context).brightness == Brightness.dark,
            editing: _editing,
            draft: _draft,
            controls: _draft == null ? null : _controls(context, _draft!),
            onPick: _pick,
            onDraftMoved: (item) => setState(() => _draft = item),
            onRegion: _openRegion,
            regionText: (r) => (
              regionName(l10n, r),
              _farm.level >= r.level
                  ? l10n.farmRegionPrice(r.price)
                  : l10n.farmRegionLevel(r.level),
            ),
          ),
          SafeArea(
            minimum: const EdgeInsets.all(AppSpacing.l),
            child: Column(
              children: _editing ? _editChrome(context) : _viewChrome(context),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _viewChrome(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    return [
      Row(
        children: [
          _RoundButton(
            icon: Icons.arrow_back_rounded,
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: () => Navigator.maybePop(context),
          ),
          const Spacer(),
          const _FrameMeter(),
          const SizedBox(width: AppSpacing.s),
          CoinPill(coins: _farm.coins),
        ],
      ),
      const Spacer(),
      Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          _RoundButton(
            icon: Icons.storefront_rounded,
            tooltip: l10n.farmDecor,
            onPressed: _shop,
          ),
          const SizedBox(width: AppSpacing.s),
          _RoundButton(
            icon: Icons.edit_rounded,
            tooltip: l10n.farmEdit,
            onPressed: () => setState(() => _editing = true),
          ),
        ],
      ),
      const SizedBox(height: AppSpacing.m),
      SegmentedButton<FarmSample>(
        style: SegmentedButton.styleFrom(
          backgroundColor: c.surface,
          foregroundColor: c.text,
          selectedBackgroundColor: c.primary,
          selectedForegroundColor: c.onPrimary,
          side: BorderSide(color: c.line),
          minimumSize: const Size(0, AppSpacing.minTouch),
        ),
        showSelectedIcon: false,
        segments: [
          for (final s in FarmSample.values)
            ButtonSegment(
              value: s,
              label: Text(switch (s) {
                FarmSample.start => l10n.farmPreviewStart,
                FarmSample.middle => l10n.farmPreviewMiddle,
                FarmSample.full => l10n.farmPreviewFull,
              }),
            ),
        ],
        selected: {_sample},
        onSelectionChanged: (s) => _show(s.first),
      ),
    ];
  }

  List<Widget> _editChrome(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final stored = _farm.stored
        .where((i) => i.id != _draft?.id)
        .toList(growable: false);
    // Aynı türden olanlar tek kutuda, sayısıyla.
    final groups = <String, List<FarmItem>>{};
    for (final i in stored) {
      (groups[i.species ?? i.thing.name] ??= []).add(i);
    }
    return [
      _Panel(
        child: Row(
          children: [
            const SizedBox(width: AppSpacing.s),
            Expanded(
              child: Text(
                l10n.farmEditTitle,
                style: AppTypography.body.copyWith(
                  color: c.text,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, AppSpacing.minTouch),
              ),
              onPressed: _finish,
              child: Text(l10n.farmEditDone),
            ),
          ],
        ),
      ),
      const SizedBox(height: AppSpacing.s),
      Row(
        children: [
          const _FrameMeter(),
          const Spacer(),
          CoinPill(coins: _farm.coins),
        ],
      ),
      const Spacer(),
      _Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const SizedBox(width: AppSpacing.s),
                Expanded(
                  child: Text(
                    groups.isEmpty ? l10n.farmStorageEmpty : l10n.farmStorage,
                    style: AppTypography.small.copyWith(color: c.textSecondary),
                  ),
                ),
                TextButton.icon(
                  onPressed: _shop,
                  icon: const Icon(Icons.storefront_rounded, size: 20),
                  label: Text(l10n.farmDecor),
                ),
              ],
            ),
            if (groups.isNotEmpty)
              SizedBox(
                height: 92,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final g in groups.values)
                      _StoredCard(
                        item: g.first,
                        count: g.length,
                        onTap: _buying ? null : () => _bring(g.first),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    ];
  }

  Widget _controls(BuildContext context, FarmItem draft) {
    final l10n = context.l10n;
    final c = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.s,
      children: [
        _RoundButton(
          icon: Icons.close_rounded,
          tooltip: l10n.cancel,
          color: c.error,
          onPressed: () => setState(_drop),
        ),
        if (draft.thing.flips)
          _RoundButton(
            icon: Icons.flip_rounded,
            tooltip: l10n.farmTurnItem,
            onPressed: () => setState(() => _draft = draft.flip()),
          ),
        if (draft.thing.storable && !_buying)
          _RoundButton(
            icon: Icons.inventory_2_outlined,
            tooltip: l10n.farmStoreItem,
            onPressed: _store,
          ),
        _RoundButton(
          icon: Icons.check_rounded,
          tooltip: l10n.farmPlaceHere,
          filled: true,
          onPressed: _farm.fits(draft) ? _confirm : null,
        ),
      ],
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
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
class _Panel extends StatelessWidget {
  const _Panel({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.surface,
    borderRadius: BorderRadius.circular(AppRadius.card),
    child: Padding(padding: const EdgeInsets.all(AppSpacing.s), child: child),
  );
}

/// Depodaki bir tür: resmi, adı ve sayısı.
class _StoredCard extends StatelessWidget {
  const _StoredCard({
    required this.item,
    required this.count,
    required this.onTap,
  });

  final FarmItem item;
  final int count;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.s),
      child: Material(
        color: c.background,
        borderRadius: BorderRadius.circular(AppRadius.button),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minWidth: 84),
            padding: const EdgeInsets.all(AppSpacing.s),
            child: Column(
              children: [
                Expanded(
                  child: SizedBox(
                    width: 60,
                    child: FarmThingView(
                      thing: item.thing,
                      species: item.species,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${storedName(context.l10n, item)} · $count',
                  maxLines: 1,
                  style: AppTypography.small.copyWith(color: c.text),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Akıcılık göstergesi: son 1 saniyede çizilen kare ve en uzun kare süresi.
class _FrameMeter extends StatefulWidget {
  const _FrameMeter();

  @override
  State<_FrameMeter> createState() => _FrameMeterState();
}

class _FrameMeterState extends State<_FrameMeter> {
  final _frames = <FrameTiming>[];
  int _fps = 0;
  int _worst = 0;

  @override
  void initState() {
    super.initState();
    SchedulerBinding.instance.addTimingsCallback(_onTimings);
  }

  @override
  void dispose() {
    SchedulerBinding.instance.removeTimingsCallback(_onTimings);
    super.dispose();
  }

  void _onTimings(List<FrameTiming> timings) {
    _frames.addAll(timings);
    int at(FrameTiming f) => f.timestampInMicroseconds(FramePhase.rasterFinish);
    final span = at(_frames.last) - at(_frames.first);
    if (span < 1000000) return;
    // Arayüz ve çizim ayrı iş parçacığında; kareyi uzun olan belirler.
    final worst = _frames
        .map(
          (f) => f.buildDuration > f.rasterDuration
              ? f.buildDuration
              : f.rasterDuration,
        )
        .reduce((a, b) => a > b ? a : b);
    setState(() {
      _fps = ((_frames.length - 1) * 1000000 / span).round();
      _worst = (worst.inMicroseconds / 1000).round();
    });
    _frames.clear();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.m,
          vertical: AppSpacing.s,
        ),
        child: Text(
          context.l10n.farmPreviewFrames(_fps, _worst),
          style: AppTypography.small.copyWith(color: c.text),
        ),
      ),
    );
  }
}
