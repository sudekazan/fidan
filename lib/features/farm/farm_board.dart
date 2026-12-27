import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/layout.dart';
import '../../core/rules/farm_rules.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/pills.dart';
import '../../l10n/l10n.dart';
import 'farm_editing.dart';
import 'farm_layout.dart';
import 'farm_list_sheet.dart';
import 'farm_level_dialog.dart';
import 'farm_model.dart';
import 'farm_names.dart';
import 'farm_scene.dart';
import 'farm_sheets.dart';
import 'farm_shop.dart';
import 'farm_shop_sheet.dart';
import 'farm_thing_view.dart';
import 'farm_tool.dart';
import 'farm_toolbox.dart';
import 'farm_work.dart';

/// Çiftliği değiştiren kural; [FarmBoard] hem ekrana hem kayda uygular.
typedef FarmChange = FarmState Function(FarmState farm);

/// Dokunulan çiftlik: toplama, biçme, ekme, yerleştirme, süs ve parsel alma.
/// Kaydetmeyi [change] yapar; ekran onu beklemeden değişir.
class FarmBoard extends StatefulWidget {
  const FarmBoard({
    super.key,
    required this.farm,
    required this.change,
    this.isPro = false,
    this.onFocus,
    this.onShare,
    this.onPro,
    this.seenLevel,
    this.onLevelSeen,
    this.leading,
    this.meter,
    this.footer,
  });

  final FarmState farm;

  /// Kuralı kalıcı duruma uygular, yeni durumu döndürür.
  final Future<FarmState> Function(FarmChange change) change;
  final bool isPro;

  /// Eksik kalan ürün için bu kadar dakika odak başlatır.
  final ValueChanged<int>? onFocus;

  /// Çiftliğin görselini paylaşır; ikinci değer düğmenin ekrandaki yeri.
  final Future<void> Function(FarmState farm, Rect origin)? onShare;

  /// Pro'ya özel ağaca dokunuldu. Boşsa Pro ağaçları dükkânda görünmez.
  final VoidCallback? onPro;

  /// Kutlaması gösterilen son seviye; null ise kutlama yapılmaz.
  final int? seenLevel;
  final ValueChanged<int>? onLevelSeen;

  /// Sol üst köşe.
  final Widget? leading;

  /// Coin'in yanında duran deneme göstergesi.
  final Widget? meter;
  final Widget? footer;

  @override
  State<FarmBoard> createState() => _FarmBoardState();
}

class _FarmBoardState extends State<FarmBoard> {
  final _scene = GlobalKey<FarmSceneState>();
  late var _farm = widget.farm;

  /// Henüz kaydedilmemiş değişiklik sayısı. Bitene kadar eski kayıt ekrana
  /// geri gelmez.
  var _saving = 0;
  var _editing = false;

  /// Alet kutusu açıksa elde tutulan alet.
  FarmTool? _tool;
  Crop _lastCrop = Crop.wheat;
  var _shopTab = ShopTab.animals;

  /// Yeri seçilmekte olan dükkân satırı; süste boş.
  FarmOffer? _offer;

  /// Alışverişe başlarken düzenleme açık mıydı?
  var _wasEditing = false;

  /// Ne kadar odak kaldığı gösterilen nesne.
  String? _looking;

  /// Yeri seçilen nesne; [_buying] ise henüz satın alınmadı.
  FarmItem? _draft;
  var _buying = false;

  @override
  void didUpdateWidget(FarmBoard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.farm != widget.farm && _saving == 0) _farm = widget.farm;
    _checkLevel();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Sekme açılınca da çalışır: arkadayken TickerMode kapalıdır.
    _checkLevel();
  }

  // -------------------------------------------------------------- Seviye

  var _celebrating = false;

  /// Çiftlik görünürken yeni seviyeyi bir kez kutlar. Veriler silinince
  /// seviye geri düşer; kutlama o zaman baştan başlar.
  void _checkLevel() {
    final seen = widget.seenLevel;
    final level = widget.farm.level;
    if (seen == null || seen == level || _celebrating) return;
    if (!TickerMode.valuesOf(context).enabled) return;
    _celebrating = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      widget.onLevelSeen?.call(level);
      if (level > seen) {
        _haptic(HapticFeedback.mediumImpact);
        final shop = await showLevelDialog(
          context,
          from: seen,
          to: level,
          owned: _farm.owned,
          isPro: widget.isPro,
        );
        if (shop && mounted) unawaited(_shop());
      }
      _celebrating = false;
    });
  }

  /// [change]'i hemen gösterir, sonra kaydeder.
  Future<void> _apply(FarmChange change) async {
    final next = change(_farm);
    if (identical(next, _farm)) return;
    setState(() => _farm = next);
    _saving++;
    FarmState? saved;
    try {
      saved = await widget.change(change);
    } finally {
      _saving--;
      if (mounted && _saving == 0) {
        setState(() => _farm = saved ?? widget.farm);
      }
    }
  }

  void _haptic(Future<void> Function() play) =>
      _scene.currentState?.haptic(play);

  // ------------------------------------------------------------- Toplama

  /// Toplar ve kazanılan coin'i [at] üstünde gösterir.
  void _collect(FarmItem at, FarmChange change) {
    final before = _farm.coins;
    _apply(change);
    _scene.currentState?.pop(at, _farm.coins - before);
    _haptic(HapticFeedback.mediumImpact);
  }

  void _onItem(FarmItem? item) {
    final what = item == null ? null : Gathering.of(item.thing);
    if (item == null) {
      setState(_putDown);
    } else if (item.thing == FarmThing.barn) {
      setState(_putDown);
      _shop(tab: ShopTab.buildings);
    } else if (item.thing == FarmThing.field) {
      setState(() {
        _putDown();
        if (item.ready) {
          _tool = FarmTool.sickle;
        } else if (item.crop == null) {
          _tool = FarmTool.seed(_lastCrop);
        } else {
          _looking = item.id;
        }
      });
      // Hazır tarla dokununca biçilir; sıra sonraki tarlada ya da tohumda.
      if (item.ready) {
        _work(item);
        _workEnd();
      }
    } else if (what != null) {
      final after = _farm.gather(what, isPro: widget.isPro);
      setState(() {
        _putDown();
        // Hazır olmayan ağaca dokunulduysa öbürleri toplanmaz.
        if (what == Gathering.fruit ? !item.ready : identical(after, _farm)) {
          _looking = item.id;
        }
      });
      if (_looking == null) {
        _collect(item, (f) => f.gather(what, isPro: widget.isPro));
      }
    }
  }

  /// Her ürünün üstünde kendi coin'i yükselir.
  void _collectAll() {
    final isPro = widget.isPro;
    final scene = _scene.currentState;
    for (final item in _farm.placed) {
      final what = Gathering.of(item.thing);
      final coins = switch (what) {
        Gathering.milk ||
        Gathering.eggs => _farm.gather(what!, isPro: isPro).coins - _farm.coins,
        _ when item.ready =>
          item.batches * harvestCoins(item.produce!, isPro: isPro),
        _ => 0,
      };
      scene?.pop(item, coins);
    }
    _apply((f) => f.gatherAll(isPro: isPro));
    _haptic(HapticFeedback.mediumImpact);
  }

  void _putDown() {
    _tool = null;
    _looking = null;
  }

  void _work(FarmItem field) {
    final crop = _tool?.crop;
    if (crop == null) {
      if (!field.ready) return;
      _lastCrop = field.crop!;
      _collect(field, (f) => f.reap(field.id, isPro: widget.isPro));
    } else if (_farm.canSow(field, crop)) {
      _lastCrop = crop;
      _apply((f) => f.sow(field.id, crop));
      _haptic(HapticFeedback.lightImpact);
    }
  }

  /// Parmak kalktı: biçme bittiyse sıra tohumda, ekim bittiyse kutu kapanır.
  void _workEnd() => setState(() {
    final empty = _farm.fields.any((f) => f.crop == null);
    if (_tool == FarmTool.sickle) {
      if (_farm.fields.any((f) => f.ready)) return;
      _tool = empty ? FarmTool.seed(_lastCrop) : null;
    } else if (!empty) {
      _tool = null;
    }
  });

  // --------------------------------------------------------- Yerleştirme

  void _drop() {
    _draft = null;
    _buying = false;
    _offer = null;
  }

  /// Yer uygunsa kaydeder; değilse nesne eski yerinde kalır.
  void _keep() {
    final draft = _draft;
    if (draft != null && _farm.fits(draft)) {
      final buying = _buying, offer = _offer, isPro = widget.isPro;
      _apply(
        (f) => offer != null
            ? f.buyOffer(offer, at: draft, isPro: isPro)
            : buying
            ? f.buy(draft)
            : f.put(draft),
      );
    }
    _drop();
  }

  void _pick(FarmItem item) => setState(() {
    // Alınmakta olan süs önce onaylanır ya da bırakılır.
    if (_buying) return;
    _keep();
    _putDown();
    _editing = true;
    _draft = item;
  });

  void _confirm() => setState(() {
    final draft = _draft!;
    final again =
        _buying &&
        (draft.thing == FarmThing.path || draft.thing == FarmThing.fence);
    final offer = _offer, before = _farm;
    _keep();
    if (offer != null) {
      if (identical(before, _farm)) {
        _say(context.l10n.farmNoRoom);
        return;
      }
      _haptic(HapticFeedback.mediumImpact);
      // Ahırla gelen ağılın yeri de hemen seçilebilsin.
      if (draft.thing == FarmThing.barn) {
        _draft = _farm.first(FarmThing.cowPen);
      } else {
        _editing = _wasEditing;
      }
    }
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
    final item = _draft!;
    _apply((f) => f.store(item));
    _drop();
  });

  /// Depodaki ya da yeni bir nesneyi ekranın ortasına getirir.
  void _bring(FarmItem item, {bool buying = false, FarmOffer? offer}) {
    final placed = _farm.placeNear(item, _scene.currentState!.viewCenter);
    if (placed == null) {
      _say(context.l10n.farmNoRoom);
      return;
    }
    setState(() {
      if (!_buying) _keep();
      _putDown();
      _wasEditing = _editing;
      _editing = true;
      _draft = placed;
      _buying = buying;
      _offer = offer;
    });
  }

  /// [tab] verilmezse dükkân, alınabilecek bir şey olan sekmede açılır.
  Future<void> _shop({ShopTab? tab}) async {
    setState(() {
      if (_buying) _drop();
      _keep();
    });
    _shopTab = tab ?? openingTab(_farm, _shopTab, isPro: widget.isPro);
    final choice = await showShopSheet(
      context,
      _farm,
      tab: _shopTab,
      onTab: (t) => _shopTab = t,
      isPro: widget.isPro,
      showPro: widget.onPro != null,
    );
    if (!mounted) return;
    switch (choice) {
      case DecorChoice(:final decor):
        _bring(_farm.newItem(decor), buying: true);
      case OfferChoice(:final offer):
        if (_farm.itemOf(offer) case final item?) {
          _bring(item, buying: true, offer: offer);
        } else {
          _grow(offer);
        }
      case ProChoice():
        widget.onPro?.call();
      case null:
        break;
    }
  }

  /// Yeri olmayanlar hemen alınır: yeni hayvan ya da binanın büyümesi.
  void _grow(FarmOffer offer) {
    _apply((f) => f.buyOffer(offer, isPro: widget.isPro));
    _haptic(HapticFeedback.mediumImpact);
    final at = _farm.first(switch (offer.kind) {
      OfferKind.cow => FarmThing.cowPen,
      OfferKind.barn => FarmThing.barn,
      _ => FarmThing.henPen,
    });
    if (at != null) _scene.currentState?.lookAt(at);
  }

  /// Haritayı görmeden kullananlar için aynı işler liste olarak.
  Future<void> _openList() async {
    setState(_putDown);
    final parcel = await showFarmList(
      context,
      _farm,
      isPro: widget.isPro,
      change: (change) {
        _apply(change);
        return _farm;
      },
    );
    if (parcel != null && mounted) await _openParcel(parcel);
  }

  void _say(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _openParcel(FarmParcel parcel) async {
    if (_draft != null) return;
    if (await showParcelSheet(context, _farm, parcel) && mounted) {
      await _apply((f) => f.buyParcel(parcel));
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
            top: context.mapTop,
            night: Theme.of(context).brightness == Brightness.dark,
            editing: _editing,
            draft: _draft,
            controls: _draft == null ? null : _controls(context, _draft!),
            onPick: _pick,
            onDraftMoved: (item) => setState(() => _draft = item),
            onParcel: _openParcel,
            label: l10n.farmMapA11y(_farm.readyIds.length),
            levelText: l10n.farmRegionLevel,
            tool: _tool,
            onItem: _onItem,
            onWork: _work,
            onWorkEnd: _workEnd,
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
    return [
      Row(
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: widget.leading,
            ),
          ),
          const SizedBox(width: AppSpacing.s),
          ?widget.meter,
          if (widget.onShare case final share?)
            Builder(
              builder: (context) => FarmLabelButton(
                icon: Icons.ios_share_rounded,
                label: l10n.share,
                onPressed: () {
                  final box = context.findRenderObject()! as RenderBox;
                  share(_farm, box.localToGlobal(Offset.zero) & box.size);
                },
              ),
            ),
          const SizedBox(width: AppSpacing.s),
          CoinPill(coins: _farm.coins),
        ],
      ),
      const Spacer(),
      if (_tool case final tool?)
        FarmToolbox(
          farm: _farm,
          tool: tool,
          onPick: (t) => setState(() => _tool = t),
          onDrag: (at) => _scene.currentState?.sweepTo(at),
          onDragEnd: () => _scene.currentState?.endSweep(),
          onClose: () => setState(_putDown),
        )
      else if (_farm.items.where((i) => i.id == _looking).firstOrNull
          case final item?)
        FarmProgressCard(
          farm: _farm,
          item: item,
          onFocus: widget.onFocus,
          onClose: () => setState(_putDown),
        )
      else ...[
        Row(
          children: [
            Expanded(
              child: _farm.readyIds.isEmpty
                  ? const SizedBox()
                  : Align(
                      alignment: Alignment.centerLeft,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, AppSpacing.minTouch),
                        ),
                        onPressed: _collectAll,
                        icon: const Icon(Icons.shopping_basket_rounded),
                        label: Text(l10n.farmCollectAll),
                      ),
                    ),
            ),
            if (MediaQuery.accessibleNavigationOf(context)) ...[
              const SizedBox(width: AppSpacing.s),
              FarmLabelButton(
                icon: Icons.list_rounded,
                label: l10n.farmList,
                onPressed: _openList,
              ),
            ],
            const SizedBox(width: AppSpacing.s),
            FarmLabelButton(
              icon: Icons.storefront_rounded,
              label: l10n.farmShop,
              onPressed: _shop,
            ),
            const SizedBox(width: AppSpacing.s),
            FarmLabelButton(
              icon: Icons.edit_rounded,
              label: l10n.farmEdit,
              onPressed: () => setState(() => _editing = true),
            ),
          ],
        ),
        if (widget.footer != null) ...[
          const SizedBox(height: AppSpacing.m),
          widget.footer!,
        ],
      ],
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
      FarmPanel(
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
          ?widget.meter,
          const Spacer(),
          CoinPill(coins: _farm.coins),
        ],
      ),
      const Spacer(),
      FarmPanel(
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
                  label: Text(l10n.farmShop),
                ),
              ],
            ),
            if (groups.isNotEmpty)
              SizedBox(
                height: 72 + MediaQuery.textScalerOf(context).scale(20),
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
        FarmLabelButton(
          icon: Icons.close_rounded,
          label: l10n.cancel,
          color: c.error,
          onPressed: () => setState(_drop),
        ),
        if (draft.thing.flips)
          FarmLabelButton(
            icon: Icons.flip_rounded,
            label: l10n.farmTurnItem,
            onPressed: () => setState(() => _draft = draft.flip()),
          ),
        if (draft.thing.storable && !_buying)
          FarmLabelButton(
            icon: Icons.inventory_2_outlined,
            label: l10n.farmStoreItem,
            onPressed: _store,
          ),
        FarmLabelButton(
          icon: Icons.check_rounded,
          label: l10n.farmPlaceHere,
          filled: true,
          onPressed: _farm.fits(draft) ? _confirm : null,
        ),
      ],
    );
  }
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
