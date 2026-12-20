import 'package:flutter/services.dart';

/// Yerel koddan gelen cihaz olayları.
enum DeviceEvent { locked, unlocked, callStarted, callEnded }

/// iOS: kilit (korumalı veri + ekran parlaklığı), arama (CallKit).
/// Android: ekran kapanması ve kilit açılması.
class DeviceEvents {
  static const _channel = EventChannel('fidan/device_events');

  static Stream<DeviceEvent> stream() => _channel.receiveBroadcastStream().map(
    (e) => switch (e) {
      'locked' => DeviceEvent.locked,
      'unlocked' => DeviceEvent.unlocked,
      'callStarted' => DeviceEvent.callStarted,
      _ => DeviceEvent.callEnded,
    },
  );
}
