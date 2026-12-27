import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/blocking/app_blocking.dart';
import '../../core/live_activity/live_activity.dart';
import '../account/farm_backup.dart';
import 'device_events.dart';
import '../../data/repositories/session_repository.dart';
import 'focus_controller.dart';

/// Uygulamaya dönüşü ve telefon aramalarını izler; odak denetleyicisine
/// iletir. Uygulamadan çıkmak ya da ekranı kapatmak seansı etkilemez.
class FocusGuard extends ConsumerStatefulWidget {
  const FocusGuard({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<FocusGuard> createState() => _FocusGuardState();
}

class _FocusGuardState extends ConsumerState<FocusGuard> {
  late final AppLifecycleListener _lifecycle;
  StreamSubscription<DeviceEvent>? _events;

  FocusController get _ctrl => ref.read(focusControllerProvider.notifier);

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      // Dışarıdayken süre dolduysa seans dönünce tamamlanır; gün
      // değiştiyse "Bugün" sıfırdan başlar. Ekran Süresi izni iPhone
      // ayarlarından değişmiş olabilir, yeniden okunur.
      onShow: () {
        ref.invalidate(todayProvider);
        ref.invalidate(blockingStatusProvider);
        _ctrl.tick();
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
      case DeviceEvent.callStarted:
        _ctrl.pause();
      case DeviceEvent.callEnded:
        _ctrl.resume();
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
