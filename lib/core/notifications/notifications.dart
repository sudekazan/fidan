import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show Locale;
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../l10n/l10n.dart';
import '../settings/settings.dart';

/// Odak akışının bildirimleri. Testlerde sahtesiyle değiştirilir.
abstract class FocusNotifications {
  Future<void> scheduleFocusDone(DateTime at);
  Future<void> cancelFocusDone();
  Future<void> scheduleBreakDone(DateTime at);
  Future<void> cancelBreakDone();

  /// Uygulamadan çıkınca "geri dön" uyarısı. Kilit algılanırsa iptal edilir.
  Future<void> showLeaveWarning(int graceSeconds);
  Future<void> cancelLeaveWarning();

  /// Günlük ve seri hatırlatmalarını yeniden planlar (günde en fazla 2).
  Future<void> scheduleReminders(List<Reminder> reminders);
}

/// Planlanacak bir hatırlatma.
class Reminder {
  const Reminder({required this.at, required this.body, this.streak = false});
  final DateTime at;
  final String body;
  final bool streak;
}

abstract final class _Ids {
  static const focusDone = 1;
  static const breakDone = 2;
  static const leave = 3;
  static const reminderBase = 10; // 10–19
}

/// Cihazın kendi bildirimleri (sunucu gerekmez).
class LocalFocusNotifications implements FocusNotifications {
  LocalFocusNotifications(this._ref);

  final Ref _ref;
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  /// Uygulamanın kendi açıklaması gösterildikten sonra sistem izni istenir.
  static Future<bool> requestPermission() async {
    final plugin = FlutterLocalNotificationsPlugin();
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return await plugin
              .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin
              >()
              ?.requestPermissions(alert: true, sound: true) ??
          false;
    }
    return await plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >()
            ?.requestNotificationsPermission() ??
        false;
  }

  AppLocalizations get _l10n {
    final code =
        _ref.read(settingsProvider).localeCode ??
        PlatformDispatcher.instance.locale.languageCode;
    return lookupAppLocalizations(Locale(code == 'tr' ? 'tr' : 'en'));
  }

  Future<bool> _init() async {
    if (_ready) return true;
    try {
      tzdata.initializeTimeZones();
      await _plugin.initialize(
        settings: const InitializationSettings(
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
      );
      _ready = true;
    } on Object catch (e) {
      debugPrint('Bildirimler başlatılamadı: $e');
    }
    return _ready;
  }

  /// Uygulama öndeyken gösterilmez (ekran zaten bilgiyi veriyor).
  NotificationDetails get _quiet => const NotificationDetails(
    iOS: DarwinNotificationDetails(
      presentAlert: false,
      presentBanner: false,
      presentList: false,
      presentSound: false,
    ),
    android: AndroidNotificationDetails(
      'session',
      'Session',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  NotificationDetails get _reminder => const NotificationDetails(
    iOS: DarwinNotificationDetails(),
    android: AndroidNotificationDetails('reminders', 'Reminders'),
  );

  Future<void> _at(
    int id,
    DateTime at,
    String body,
    NotificationDetails d,
  ) async {
    if (!await _init()) return;
    if (!at.isAfter(DateTime.now())) return;
    await _plugin.zonedSchedule(
      id: id,
      scheduledDate: tz.TZDateTime.from(at.toUtc(), tz.UTC),
      notificationDetails: d,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      title: _l10n.appName,
      body: body,
    );
  }

  Future<void> _cancel(int id) async {
    if (!await _init()) return;
    await _plugin.cancel(id: id);
  }

  @override
  Future<void> scheduleFocusDone(DateTime at) =>
      _at(_Ids.focusDone, at, _l10n.focusDoneNotif, _quiet);

  @override
  Future<void> cancelFocusDone() => _cancel(_Ids.focusDone);

  @override
  Future<void> scheduleBreakDone(DateTime at) =>
      _at(_Ids.breakDone, at, _l10n.breakDoneNotif, _quiet);

  @override
  Future<void> cancelBreakDone() => _cancel(_Ids.breakDone);

  @override
  Future<void> showLeaveWarning(int graceSeconds) {
    final body = graceSeconds == 0
        ? _l10n.leaveWarningNow
        : _l10n.leaveWarning(graceSeconds);
    // Kilit olayının gelmesi için kısa bir bekleme; kilitlenirse iptal edilir.
    return _at(
      _Ids.leave,
      DateTime.now().add(const Duration(milliseconds: 1500)),
      body,
      _reminder,
    );
  }

  @override
  Future<void> cancelLeaveWarning() => _cancel(_Ids.leave);

  @override
  Future<void> scheduleReminders(List<Reminder> reminders) async {
    if (!await _init()) return;
    for (var i = 0; i < 10; i++) {
      await _plugin.cancel(id: _Ids.reminderBase + i);
    }
    for (var i = 0; i < reminders.length && i < 10; i++) {
      final r = reminders[i];
      await _at(_Ids.reminderBase + i, r.at, r.body, _reminder);
    }
  }
}

final focusNotificationsProvider = Provider<FocusNotifications>(
  LocalFocusNotifications.new,
);
