import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Pil için: ekrana 1 dakika dokunulmazsa sürekli animasyonlar durur,
/// dokununca devam eder.
class MotionAllowed extends Notifier<bool> {
  Timer? _timer;

  @override
  bool build() {
    ref.onDispose(() => _timer?.cancel());
    _arm();
    return true;
  }

  void touched() {
    if (!state) state = true;
    _arm();
  }

  void _arm() {
    _timer?.cancel();
    _timer = Timer(const Duration(minutes: 1), () => state = false);
  }
}

final motionAllowedProvider = NotifierProvider<MotionAllowed, bool>(
  MotionAllowed.new,
);

/// Kök dinleyici: her dokunuş animasyonları yeniden başlatır.
class MotionGate extends ConsumerWidget {
  const MotionGate({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Listener(
    behavior: HitTestBehavior.translucent,
    onPointerDown: (_) => ref.read(motionAllowedProvider.notifier).touched(),
    child: child,
  );
}

extension MotionX on BuildContext {
  /// Sistemde "Hareketi azalt" açık mı?
  bool get reduceMotion => MediaQuery.disableAnimationsOf(this);
}
