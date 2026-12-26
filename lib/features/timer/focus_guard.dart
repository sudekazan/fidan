import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/live_activity/live_activity.dart';
import '../account/farm_backup.dart';
import 'device_events.dart';
import 'focus_controller.dart';

/// Uygulamadan çıkışı, ekran kilidini ve aramaları izler; odak
/// denetleyicisine iletir. Kuruma kararı denetleyicide verilir.
class FocusGuard extends ConsumerStatefulWidget {
  const FocusGuard({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<FocusGuard> createState() => _FocusGuardState();
}

class _FocusGuardState extends ConsumerState<FocusGuard> {
  late final AppLifecycleListener _lifecycle;
  StreamSubscription<DeviceEvent>? _events;
  bool _foreground = true;

  FocusController get _ctrl => ref.read(focusControllerProvider.notifier);

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: () {
        _foreground = false;
        _ctrl.onAppHidden();
      },
      onShow: () {
        _foreground = true;
        _ctrl.onAppResumed();
      },
    );
    try {
      _events = DeviceEvents.stream().listen(_onEvent, onError: (_) {});
    } on Object {
      // Testlerde ya da desteklenmeyen platformda yerel kanal yok.
    }
  }

  void _onEvent(DeviceEvent e) {
    switch (e) {
      case DeviceEvent.locked:
        _ctrl.onLocked();
      case DeviceEvent.unlocked:
        _ctrl.onUnlocked(inForeground: _foreground);
      case DeviceEvent.callStarted:
        _ctrl.onCallStarted();
      case DeviceEvent.callEnded:
        _ctrl.onCallEnded(inForeground: _foreground);
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _events?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Kilit ekranı kartı odak durumunu izler.
    ref.watch(liveActivitySyncProvider);
    ref.watch(farmBackupProvider);
    return widget.child;
  }
}
