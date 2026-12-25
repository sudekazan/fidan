import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show immutable;
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/analytics.dart';
import '../../core/notifications/notifications.dart';
import '../../core/blocking/app_blocking.dart';
import '../../core/rules/game_rules.dart';
import '../../core/notifications/reminder_plan.dart';
import '../../core/settings/settings.dart';
import '../../data/database/app_database.dart';
import '../../data/repositories/progress_repository.dart';
import '../../data/repositories/session_repository.dart';
import '../account/account_controller.dart';
import '../pro/pro_controller.dart';
import 'focus_timer.dart';

enum FocusPhase { idle, focusing, completed, withered, onBreak }

/// Ağacın neden kuruduğu (kullanıcıya nedeni söylemek için).
enum WitherReason { gaveUp, leftApp }

@immutable
class FocusState {
  const FocusState({
    this.phase = FocusPhase.idle,
    this.session,
    this.timer,
    this.result,
    this.witherReason,
    this.cyclePosition = 0,
    this.isLongBreak = false,
  });

  final FocusPhase phase;

  /// Odak sırasında veritabanındaki seans.
  final Session? session;

  /// Odak ya da mola zamanlayıcısı.
  final FocusTimer? timer;

  /// Biten seansın sonucu (tamamlandı/kurudu ekranı için).
  final SessionResult? result;
  final WitherReason? witherReason;

  /// Pomodoro döngüsünde sıradaki (ya da süren) odağın sırası, 0'dan başlar.
  final int cyclePosition;
  final bool isLongBreak;

  bool get isStopwatch => timer?.isStopwatch ?? false;

  FocusState copyWith({
    FocusPhase? phase,
    Session? Function()? session,
    FocusTimer? Function()? timer,
    SessionResult? Function()? result,
    WitherReason? Function()? witherReason,
    int? cyclePosition,
    bool? isLongBreak,
  }) {
    return FocusState(
      phase: phase ?? this.phase,
      session: session != null ? session() : this.session,
      timer: timer != null ? timer() : this.timer,
      result: result != null ? result() : this.result,
      witherReason: witherReason != null ? witherReason() : this.witherReason,
      cyclePosition: cyclePosition ?? this.cyclePosition,
      isLongBreak: isLongBreak ?? this.isLongBreak,
    );
  }
}

/// Odak akışı: boşta → odak → tamamlandı → mola → boşta.
/// Süre her zaman zaman damgasıyla hesaplanır; durum veritabanına ve
/// cihaz ayarlarına yazılır, uygulama kapanıp açılınca geri yüklenir.
class FocusController extends Notifier<FocusState> {
  static const _kCycle = 'focus.cyclePosition';
  static const _kPausedTotal = 'focus.pausedTotalMs';
  static const _kPausedAt = 'focus.pausedAtMs';
  static const _kBreakStart = 'focus.breakStartMs';
  static const _kBreakSeconds = 'focus.breakSeconds';
  static const _kBreakLong = 'focus.breakLong';
  static const _kLeftAt = 'focus.leftAtMs';
  static const _kLockedAway = 'focus.lockedAway';

  final _random = Random();

  /// Seans bitirilirken true. Sayaç her saniye çağırır; veritabanı yazarken
  /// gelen ikinci çağrı seansı yeniden bitirmesin.
  var _ending = false;

  Clock get _now => ref.read(clockProvider);
  SessionRepository get _sessions => ref.read(sessionRepositoryProvider);
  AppSettings get _settings => ref.read(settingsProvider);
  FocusNotifications get _notify => ref.read(focusNotificationsProvider);
  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  FocusState build() {
    final prefs = ref.read(sharedPreferencesProvider);
    return FocusState(cyclePosition: prefs.getInt(_kCycle) ?? 0);
  }

  /// Uygulama açılınca yarım kalan seansı ya da molayı geri yükler.
  Future<void> restore() async {
    final running = await _sessions.running();
    if (running != null) {
      final pausedAtMs = _prefs.getInt(_kPausedAt);
      final timer = FocusTimer(
        startedAt: running.startedAt,
        plannedDuration: running.plannedSeconds == null
            ? null
            : Duration(seconds: running.plannedSeconds!),
        pausedTotal: Duration(milliseconds: _prefs.getInt(_kPausedTotal) ?? 0),
        pausedAt: pausedAtMs == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(pausedAtMs),
      );
      state = state.copyWith(
        phase: FocusPhase.focusing,
        session: () => running,
        timer: () => timer,
      );
      // Uygulama dışarıdayken kapanmış olabilir: çıkış kuralı uygulanır.
      await onAppResumed();
      final t = state.timer;
      if (state.phase == FocusPhase.focusing && t != null && !t.isPaused) {
        await _shieldOn(
          t.endsAt(_now()) ?? running.startedAt.add(stopwatchShieldLimit),
        );
      }
      return;
    }
    // Süren seans yok: önceki çalıştırmadan kalkan kalmışsa kaldır.
    await _shieldOff();
    final breakStart = _prefs.getInt(_kBreakStart);
    if (breakStart != null) {
      state = state.copyWith(
        phase: FocusPhase.onBreak,
        isLongBreak: _prefs.getBool(_kBreakLong) ?? false,
        timer: () => FocusTimer(
          startedAt: DateTime.fromMillisecondsSinceEpoch(breakStart),
          plannedDuration: Duration(
            seconds: _prefs.getInt(_kBreakSeconds) ?? 0,
          ),
        ),
      );
    }
  }

  /// Odak seansını başlatır.
  /// [minutes] verilirse (koç adımı) ayardaki süre yerine o kadar Pomodoro.
  Future<void> start({int? minutes}) async {
    if (state.phase == FocusPhase.focusing) return;
    final s = _settings;
    final speciesId = await _resolveSpecies(s.speciesId);
    final stopwatch = minutes == null && s.stopwatchMode;
    final planned = stopwatch
        ? null
        : Duration(minutes: minutes ?? s.focusMinutes);
    final shielded = await _shieldOn(
      _now().add(planned ?? stopwatchShieldLimit),
    );
    final session = await _sessions.start(
      blockingUsed: shielded,
      mode: stopwatch ? SessionMode.stopwatch : SessionMode.pomodoro,
      speciesId: speciesId,
      plannedSeconds: planned?.inSeconds,
      tagId: s.tagId,
      cycleIndex: state.cyclePosition,
    );
    await _clearBreak();
    await _savePause(null);
    await _clearLeave();
    await _notify.cancelBreakDone();
    if (planned != null) {
      await _notify.scheduleFocusDone(session.startedAt.add(planned));
    }
    state = state.copyWith(
      phase: FocusPhase.focusing,
      session: () => session,
      timer: () =>
          FocusTimer(startedAt: session.startedAt, plannedDuration: planned),
      result: () => null,
      witherReason: () => null,
    );
  }

  /// Ekran her saniye çağırır: süre dolduysa seansı tamamlar.
  Future<void> tick() async {
    final timer = state.timer;
    if (state.phase != FocusPhase.focusing || timer == null) return;
    if (!timer.isStopwatch && timer.isFinished(_now())) {
      await _endOnce(_complete);
    }
  }

  /// Kronometrede "Bitir".
  Future<void> finishStopwatch() async {
    if (state.phase == FocusPhase.focusing && state.isStopwatch) {
      await _endOnce(_complete);
    }
  }

  Future<void> _endOnce(Future<void> Function() end) async {
    if (_ending) return;
    _ending = true;
    try {
      await end();
    } finally {
      _ending = false;
    }
  }

  /// Vazgeçme onaylandı ya da uygulamadan çıkış süresi aşıldı.
  Future<void> wither(WitherReason reason) => _endOnce(() => _wither(reason));

  Future<void> _wither(WitherReason reason) async {
    final session = state.session;
    final timer = state.timer;
    if (state.phase != FocusPhase.focusing ||
        session == null ||
        timer == null) {
      return;
    }
    final result = await _sessions.wither(
      session.id,
      focused: timer.elapsed(_now()),
    );
    await _shieldOff();
    Analytics.send(Signal.sessionWithered, {'reason': reason.name});
    // Kesinti döngüyü sıfırlar.
    await _prefs.setInt(_kCycle, 0);
    await _savePause(null);
    await _clearLeave();
    await _notify.cancelFocusDone();
    await _notify.cancelLeaveWarning();
    state = state.copyWith(
      phase: FocusPhase.withered,
      session: () => null,
      timer: () => null,
      result: () => result,
      witherReason: () => reason,
      cyclePosition: 0,
    );
  }

  /// Telefon araması başladı: sayaç durur.
  Future<void> pause() async {
    final timer = state.timer;
    if (state.phase != FocusPhase.focusing || timer == null || timer.isPaused) {
      return;
    }
    final paused = timer.pause(_now());
    await _savePause(paused);
    await _notify.cancelFocusDone();
    state = state.copyWith(timer: () => paused);
  }

  /// Arama bitti: kaldığı yerden devam eder.
  Future<void> resume() async {
    final timer = state.timer;
    if (state.phase != FocusPhase.focusing ||
        timer == null ||
        !timer.isPaused) {
      return;
    }
    final resumed = timer.resume(_now());
    await _savePause(resumed);
    final end = resumed.endsAt(_now());
    if (end != null) {
      await _notify.scheduleFocusDone(end);
      await _shieldOn(end);
    }
    state = state.copyWith(timer: () => resumed);
    await tick();
  }

  /// "Molaya başla".
  Future<void> startBreak() async {
    final s = _settings;
    final minutes = state.isLongBreak
        ? s.longBreakMinutes
        : s.shortBreakMinutes;
    final timer = FocusTimer.start(_now(), planned: Duration(minutes: minutes));
    await _prefs.setInt(_kBreakStart, timer.startedAt.millisecondsSinceEpoch);
    await _prefs.setInt(_kBreakSeconds, minutes * 60);
    await _prefs.setBool(_kBreakLong, state.isLongBreak);
    await _notify.scheduleBreakDone(timer.endsAt(timer.startedAt)!);
    state = state.copyWith(
      phase: FocusPhase.onBreak,
      timer: () => timer,
      result: () => null,
    );
  }

  /// "Molayı atla", "Molayı bitir" ya da kurumadan sonra odak ekranına dön.
  Future<void> backToIdle() async {
    await _clearBreak();
    await _notify.cancelBreakDone();
    state = state.copyWith(
      phase: FocusPhase.idle,
      timer: () => null,
      result: () => null,
      witherReason: () => null,
    );
  }

  // ------------------------------------------------------------ Çıkış kuralı

  /// Uygulama arka plana gitti. Odak sürerken çıkış anı kaydedilir.
  /// Çıkış sayılırsa true döner (geri dön bildirimi gönderilsin diye).
  Future<bool> onAppHidden() async {
    final timer = state.timer;
    if (state.phase != FocusPhase.focusing || timer == null) return false;
    // Arama sırasında sayaç durur, çıkış sayılmaz.
    if (timer.isPaused) return false;
    if (_prefs.getInt(_kLeftAt) != null) return false;
    await _prefs.setInt(_kLeftAt, _now().millisecondsSinceEpoch);
    await _prefs.setBool(_kLockedAway, false);
    await _notify.showLeaveWarning(_settings.graceSeconds);
    return true;
  }

  /// Ekran kilitlendi: bu çıkış ceza sayılmaz.
  Future<void> onLocked() async {
    if (_prefs.getInt(_kLeftAt) == null) return;
    await _prefs.setBool(_kLockedAway, true);
    await _notify.cancelLeaveWarning();
  }

  /// Kilit açıldı ama uygulama hâlâ arka planda: çıkış süresi yeniden başlar.
  Future<void> onUnlocked({required bool inForeground}) async {
    if (inForeground || state.phase != FocusPhase.focusing) return;
    if (_prefs.getInt(_kLeftAt) == null) return;
    await _prefs.setInt(_kLeftAt, _now().millisecondsSinceEpoch);
    await _prefs.setBool(_kLockedAway, false);
  }

  /// Telefon araması başladı: sayaç durur, çıkış sayılmaz.
  Future<void> onCallStarted() async {
    await _clearLeave();
    await pause();
  }

  /// Arama bitti: sayaç devam eder. Uygulama arka plandaysa çıkış başlar.
  Future<void> onCallEnded({required bool inForeground}) async {
    await resume();
    if (!inForeground) await onAppHidden();
  }

  /// Uygulamaya dönüldü: tanınan süre aşıldıysa ağaç kurur.
  /// Bitiş anından sonra geçen süre sayılmaz.
  Future<void> onAppResumed() async {
    final leftAtMs = _prefs.getInt(_kLeftAt);
    final locked = _prefs.getBool(_kLockedAway) ?? false;
    await _clearLeave();
    if (leftAtMs != null) await _notify.cancelLeaveWarning();
    final timer = state.timer;
    if (state.phase != FocusPhase.focusing || timer == null) return;
    if (leftAtMs != null && !locked) {
      final leftAt = DateTime.fromMillisecondsSinceEpoch(leftAtMs);
      final now = _now();
      final end = timer.endsAt(now);
      final until = end != null && end.isBefore(now) ? end : now;
      final away = until.difference(leftAt);
      if (away > Duration(seconds: _settings.graceSeconds)) {
        await wither(WitherReason.leftApp);
        return;
      }
    }
    await tick();
  }

  Future<void> _clearLeave() async {
    await _prefs.remove(_kLeftAt);
    await _prefs.remove(_kLockedAway);
  }

  Future<void> _complete() async {
    final session = state.session!;
    final timer = state.timer!;
    final focused = timer.elapsed(_now());
    final every = _settings.longBreakEvery;
    final isPomodoro = !timer.isStopwatch;
    final position = state.cyclePosition;
    final completesCycle = isPomodoro && position + 1 >= every;

    final result = await _sessions.complete(
      session.id,
      focused: focused,
      completesCycle: completesCycle,
      isPro: ref.read(isProProvider),
    );
    await _shieldOff();
    final nextPosition = isPomodoro ? (position + 1) % every : position;
    await _prefs.setInt(_kCycle, nextPosition);
    await _savePause(null);
    await _clearLeave();
    await _notify.cancelFocusDone();
    await _notify.cancelLeaveWarning();
    await ref.read(reminderServiceProvider).refresh();
    Analytics.send(Signal.sessionCompleted, {
      'mode': isPomodoro ? 'pomodoro' : 'stopwatch',
      'minutes': focused.inMinutes,
    });
    // Her seans sonunda arka planda yedekle (girişliyse).
    unawaited(ref.read(accountProvider.notifier).backupQuietly());
    state = state.copyWith(
      phase: FocusPhase.completed,
      session: () => null,
      timer: () => null,
      result: () => result,
      cyclePosition: nextPosition,
      isLongBreak: completesCycle,
    );
  }

  /// Engelleme açıksa kalkanı [until] zamanına kadar açar.
  Future<bool> _shieldOn(DateTime until) async {
    if (!ref.read(blockingActiveProvider)) return false;
    try {
      return await ref.read(appBlockingProvider).startShield(until);
    } catch (_) {
      return false;
    }
  }

  /// Kalkan her durumda kalkar (özellik sonradan kapatılmış olsa bile).
  Future<void> _shieldOff() async {
    try {
      await ref.read(appBlockingProvider).stopShield();
    } catch (_) {}
  }

  Future<String> _resolveSpecies(String choice) async {
    final isPro = ref.read(isProProvider);
    if (choice != randomSpecies) {
      // Pro bittiyse Pro türü yerine başlangıç ağacı dikilir.
      final info = speciesInfo(choice);
      return info != null && info.pro && !isPro ? starterSpeciesId : choice;
    }
    final all = await ref.read(progressRepositoryProvider).watchSpecies().first;
    final unlocked = all.where((s) => speciesAvailable(s, isPro)).toList();
    return unlocked[_random.nextInt(unlocked.length)].id;
  }

  Future<void> _savePause(FocusTimer? t) async {
    if (t == null) {
      await _prefs.remove(_kPausedTotal);
      await _prefs.remove(_kPausedAt);
      return;
    }
    await _prefs.setInt(_kPausedTotal, t.pausedTotal.inMilliseconds);
    if (t.pausedAt == null) {
      await _prefs.remove(_kPausedAt);
    } else {
      await _prefs.setInt(_kPausedAt, t.pausedAt!.millisecondsSinceEpoch);
    }
  }

  Future<void> _clearBreak() async {
    await _prefs.remove(_kBreakStart);
    await _prefs.remove(_kBreakSeconds);
    await _prefs.remove(_kBreakLong);
  }
}

final focusControllerProvider = NotifierProvider<FocusController, FocusState>(
  FocusController.new,
);
