import 'package:fidan/core/notifications/notifications.dart';

/// Bildirim çağrılarını kaydeden sahte.
class FakeNotifications implements FocusNotifications {
  final calls = <String>[];
  DateTime? focusDoneAt;

  @override
  Future<void> scheduleFocusDone(DateTime at) async {
    focusDoneAt = at;
    calls.add('focusDone');
  }

  @override
  Future<void> cancelFocusDone() async {
    focusDoneAt = null;
    calls.add('cancelFocusDone');
  }

  @override
  Future<void> scheduleBreakDone(DateTime at) async => calls.add('breakDone');

  @override
  Future<void> cancelBreakDone() async => calls.add('cancelBreakDone');

  @override
  Future<void> showLeaveWarning(int graceSeconds) async =>
      calls.add('leave:$graceSeconds');

  @override
  Future<void> cancelLeaveWarning() async => calls.add('cancelLeave');

  @override
  Future<void> scheduleReminders(List<Reminder> reminders) async =>
      calls.add('reminders:${reminders.length}');
}
