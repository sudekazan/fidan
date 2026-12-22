import 'package:fidan/core/blocking/app_blocking.dart';

/// Yerel kod yerine: kalkanın ne zaman açılıp kapandığını kaydeder.
class FakeBlocking implements AppBlocking {
  bool authorized = true;
  BlockingSelection selection = const BlockingSelection(apps: 2);
  BlockingSelection? nextPick;
  DateTime? shieldUntil;
  int stops = 0;
  bool get shieldOn => shieldUntil != null;

  @override
  bool get supported => true;
  @override
  Future<BlockingStatus> status() async =>
      (authorized: authorized, selection: selection);
  @override
  Future<bool> requestAuthorization() async => authorized = true;
  @override
  Future<BlockingSelection?> pick({
    required String title,
    required String cancel,
    required String done,
  }) async => nextPick;
  @override
  Future<BlockingSelection> commit({required bool keep}) async {
    if (keep && nextPick != null) selection = nextPick!;
    return selection;
  }

  @override
  Future<void> setShieldLook(ShieldLook look) async {}
  @override
  Future<bool> startShield(DateTime until) async {
    if (!authorized || selection.isEmpty) return false;
    shieldUntil = until;
    return true;
  }

  @override
  Future<void> stopShield() async {
    shieldUntil = null;
    stops++;
  }
}
