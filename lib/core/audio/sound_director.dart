import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/pro/pro_controller.dart';
import '../../features/timer/focus_controller.dart';
import '../../features/timer/focus_timer.dart';
import '../settings/settings.dart';
import 'sounds.dart';

/// Orman canlı sesinin ses düzeyi (belge: hafif sesle).
const forestSoundsVolume = 0.35;

typedef LoopChoice = ({String path, double volume});

/// Şu an hangi döngü sesi çalmalı? Hiçbiri değilse null.
/// Odakta seçili arka plan sesi (Pro sesi yalnızca Pro'da); odak dışında orman
/// sekmesindeyse canlı sesleri. Uygulama arka plandayken hiçbiri.
LoopChoice? desiredLoop({
  required FocusPhase phase,
  required AppSettings settings,
  required bool isPro,
  required SoundLibrary library,
  required bool onForestTab,
  required bool foreground,
}) {
  if (!foreground) return null;
  if (phase == FocusPhase.focusing) {
    final s = AmbientSound.byId(settings.ambientSound);
    if (s == null || (s.pro && !isPro)) return null;
    final path = library.ambient(s);
    return path == null ? null : (path: path, volume: 1);
  }
  if (onForestTab && settings.forestSounds) {
    final path = library.forestBirds;
    return path == null ? null : (path: path, volume: forestSoundsVolume);
  }
  return null;
}

/// Uygulama kabuğunda durur, sesleri duruma göre açıp kapatır.
class SoundDirector extends ConsumerStatefulWidget {
  const SoundDirector({
    super.key,
    required this.onForestTab,
    required this.child,
  });
  final bool onForestTab;
  final Widget child;

  @override
  ConsumerState<SoundDirector> createState() => _SoundDirectorState();
}

class _SoundDirectorState extends ConsumerState<SoundDirector>
    with WidgetsBindingObserver {
  bool _foreground = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final fg = state == AppLifecycleState.resumed;
    if (fg != _foreground) setState(() => _foreground = fg);
  }

  void _apply(LoopChoice? choice) {
    final player = ref.read(soundPlayerProvider);
    if (choice == null) {
      player.stopLoop();
    } else {
      player.loop(choice.path, volume: choice.volume);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Odak bitince bitiş sesi, yalnızca bitiş anında uygulama açıksa
    // (arka planda bittiyse bildirim zaten haber verdi).
    ref.listen(focusControllerProvider, (prev, next) {
      if (prev?.phase != FocusPhase.focusing ||
          next.phase != FocusPhase.completed ||
          !_foreground) {
        return;
      }
      final now = ref.read(clockProvider)();
      final end = prev!.timer?.endsAt(now);
      if (end != null && now.difference(end) > const Duration(seconds: 5)) {
        return;
      }
      final lib = ref.read(soundLibraryProvider).value ?? SoundLibrary.empty;
      final path = lib.completion(ref.read(settingsProvider).completionSound);
      if (path != null) ref.read(soundPlayerProvider).once(path);
    });

    final choice = desiredLoop(
      phase: ref.watch(focusControllerProvider.select((s) => s.phase)),
      settings: ref.watch(settingsProvider),
      isPro: ref.watch(isProProvider),
      library: ref.watch(soundLibraryProvider).value ?? SoundLibrary.empty,
      onForestTab: widget.onForestTab,
      foreground: _foreground,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _apply(choice);
    });
    return widget.child;
  }
}
