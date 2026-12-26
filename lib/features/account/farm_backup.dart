import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/farm_repository.dart';
import '../timer/focus_controller.dart';
import 'account_controller.dart';

/// Çiftlikte son değişiklikten bu kadar sonra yedeklenir.
const farmBackupDelay = Duration(seconds: 10);

/// Toplama, ekim ve alışverişten sonra çiftliği arka planda yedekler; yoksa
/// bir sonraki seansın sonunu beklerdi. Arka arkaya değişiklikler tek
/// yedekte toplanır. Girişsizken ve odak sırasında bir şey yapmaz.
final farmBackupProvider = Provider<void>((ref) {
  Timer? timer;
  ref.onDispose(() => timer?.cancel());
  ref.listen(farmProvider, (previous, next) {
    // İlk değer yalnızca yüklenen çiftliktir.
    if (previous?.value == null || next.value == null) return;
    if (!ref.read(accountProvider).signedIn) return;
    if (ref.read(focusControllerProvider).phase == FocusPhase.focusing) return;
    timer?.cancel();
    timer = Timer(
      farmBackupDelay,
      () => ref.read(accountProvider.notifier).backupQuietly(),
    );
  });
});
