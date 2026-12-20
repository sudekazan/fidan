import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show immutable;

import '../../data/repositories/tag_repository.dart';
import '../../features/forest/species.dart';
import '../../features/timer/focus_controller.dart';
import '../../features/timer/focus_timer.dart';
import '../../l10n/l10n.dart';
import '../format.dart';
import '../settings/settings.dart';

/// Kilit ekranı ve Dynamic Island kartının içeriği (EK D 10).
/// Kalan süreyi iOS kendisi sayar: yalnızca bitiş zamanı gönderilir.
@immutable
class LiveContent {
  const LiveContent({
    required this.kind,
    required this.start,
    required this.title,
    required this.detail,
    required this.subtitle,
    required this.image,
    this.end,
    this.paused = false,
    this.frozenClock = '',
    this.progress = 0,
  });

  /// focus, break ya da planted.
  final String kind;
  final DateTime start;

  /// Geri sayımın bitişi; kronometrede boş (ileri sayar).
  final DateTime? end;

  /// Arama sırasında sayaç durur; donmuş süre ve ilerleme gösterilir.
  final bool paused;
  final String frozenClock;
  final double progress;
  final String title;
  final String detail;
  final String subtitle;

  /// Eklentinin görsel kataloğundaki ağaç resmi.
  final String image;

  Map<String, Object?> toMap() => {
    'kind': kind,
    'start': start.millisecondsSinceEpoch / 1000,
    'end': end == null ? null : end!.millisecondsSinceEpoch / 1000,
    'paused': paused,
    'frozenClock': frozenClock,
    'progress': progress,
    'title': title,
    'detail': detail,
    'subtitle': subtitle,
    'image': image,
  };

  @override
  bool operator ==(Object other) =>
      other is LiveContent && _same(toMap(), other.toMap());

  @override
  int get hashCode => Object.hashAll(toMap().values);

  static bool _same(Map<String, Object?> a, Map<String, Object?> b) =>
      a.keys.every((k) => a[k] == b[k]);
}

/// Görsel adı: tohum ve fidan tüm türlerde aynı.
String liveTreeImage(String speciesId, TreeStage stage) => switch (stage) {
  TreeStage.seed => 'tree_seed',
  TreeStage.sapling => 'tree_sapling',
  TreeStage.young => 'tree_${speciesId}_young',
  TreeStage.mature => 'tree_${speciesId}_mature',
};

String _stageName(AppLocalizations l10n, TreeStage s) => switch (s) {
  TreeStage.seed => l10n.stageSeed,
  TreeStage.sapling => l10n.stageSapling,
  TreeStage.young => l10n.stageYoung,
  TreeStage.mature => l10n.stageMature,
};

/// Odak durumundan kart içeriği; gösterilecek bir şey yoksa boş.
LiveContent? liveContentFor(
  FocusState s,
  DateTime now, {
  required AppLocalizations l10n,
  required String? tagName,
  required int longBreakEvery,
}) {
  final timer = s.timer;
  final session = s.session;
  switch (s.phase) {
    case FocusPhase.focusing when timer != null && session != null:
      final stage = timer.stage(now);
      final tree = speciesName(l10n, session.speciesId);
      final remaining = timer.remaining(now);
      return LiveContent(
        kind: 'focus',
        start: now.subtract(timer.elapsed(now)),
        end: timer.endsAt(now),
        paused: timer.isPaused,
        frozenClock: formatClock(remaining ?? timer.elapsed(now)),
        progress: (timer.progress(now) ?? 0).clamp(0, 1).toDouble(),
        title: tagName == null
            ? l10n.liveFocusing
            : l10n.liveFocusingTag(tagName),
        detail: [
          tagName ?? l10n.liveFocusing,
          if (!timer.isStopwatch)
            l10n.focusOf(s.cyclePosition + 1, longBreakEvery),
        ].join(' · '),
        subtitle:
            '${l10n.liveTreeStage(_stageName(l10n, stage), tree)} · ${l10n.appName}',
        image: liveTreeImage(session.speciesId, stage),
      );
    case FocusPhase.onBreak when timer != null:
      final remaining = timer.remaining(now) ?? Duration.zero;
      return LiveContent(
        kind: 'break',
        start: timer.startedAt,
        end: timer.endsAt(now),
        frozenClock: formatClock(remaining),
        progress: (timer.progress(now) ?? 0).clamp(0, 1).toDouble(),
        title: l10n.liveBreak,
        detail: l10n.upNext(s.cyclePosition + 1, longBreakEvery),
        subtitle: l10n.appName,
        image: 'tree_sapling',
      );
    case FocusPhase.completed when s.result?.plantedTree ?? false:
      final species = s.result!.session.speciesId;
      return LiveContent(
        kind: 'planted',
        start: now,
        progress: 1,
        title: l10n.liveTreePlanted,
        detail: speciesName(l10n, species),
        subtitle: l10n.appName,
        image: liveTreeImage(species, TreeStage.mature),
      );
    default:
      return null;
  }
}

/// Yerel tarafla konuşan arayüz (testlerde sahtesi kullanılır).
abstract class LiveActivityChannel {
  Future<void> start(LiveContent c);
  Future<void> update(LiveContent c);

  /// [last] verilirse kart bu içerikle [dismissAfter] süre kalır.
  Future<void> end({LiveContent? last, Duration dismissAfter = Duration.zero});
}

class NativeLiveActivityChannel implements LiveActivityChannel {
  static const _channel = MethodChannel('fidan/live_activity');

  Future<void> _call(String method, [Object? args]) async {
    if (!Platform.isIOS) return;
    try {
      await _channel.invokeMethod<void>(method, args);
    } on MissingPluginException {
      // Eklenti hedefi henüz yoksa sessizce geç.
    } on PlatformException {
      // Kullanıcı Live Activity'yi kapattıysa sorun değil.
    }
  }

  @override
  Future<void> start(LiveContent c) => _call('start', c.toMap());

  @override
  Future<void> update(LiveContent c) => _call('update', c.toMap());

  @override
  Future<void> end({
    LiveContent? last,
    Duration dismissAfter = Duration.zero,
  }) => _call('end', {
    'content': last?.toMap(),
    'dismissAfter': dismissAfter.inSeconds,
  });
}

final liveActivityChannelProvider = Provider<LiveActivityChannel>(
  (ref) => NativeLiveActivityChannel(),
);

/// Odak durumunu izler, kartı başlatır, günceller ve kapatır. Ön plandayken
/// ağaç aşaması değişince 15 sn içinde güncellenir.
class LiveActivitySync {
  LiveActivitySync(this.ref) {
    ref.listen(
      focusControllerProvider,
      (_, _) => _sync(),
      fireImmediately: true,
    );
    ref.onDispose(() => _timer?.cancel());
  }

  final Ref ref;
  LiveContent? _last;
  bool _active = false;
  Timer? _timer;

  static const plantedVisible = Duration(minutes: 5);

  Future<void> _sync() async {
    final state = ref.read(focusControllerProvider);
    final now = ref.read(clockProvider)();
    final settings = ref.read(settingsProvider);
    final tags = ref.read(allTagsProvider).value ?? const [];
    final tagId = state.session?.tagId;
    final tag = tags.where((t) => t.id == tagId).firstOrNull;
    final l10n = l10nFor(settings.localeCode);
    final content = liveContentFor(
      state,
      now,
      l10n: l10n,
      tagName: tag?.name,
      longBreakEvery: settings.longBreakEvery,
    );
    final channel = ref.read(liveActivityChannelProvider);

    final running = state.phase == FocusPhase.focusing;
    if (running && _timer == null) {
      _timer = Timer.periodic(const Duration(seconds: 15), (_) => _sync());
    } else if (!running) {
      _timer?.cancel();
      _timer = null;
    }

    if (content == null) {
      if (_active) await channel.end();
      _active = false;
      _last = null;
      return;
    }
    if (content.kind == 'planted') {
      if (_active) {
        await channel.end(last: content, dismissAfter: plantedVisible);
      }
      _active = false;
      _last = null;
      return;
    }
    if (!_active) {
      _active = true;
      _last = content;
      await channel.start(content);
    } else if (content != _last) {
      _last = content;
      await channel.update(content);
    }
  }
}

final liveActivitySyncProvider = Provider<LiveActivitySync>(
  LiveActivitySync.new,
);
