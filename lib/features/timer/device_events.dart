import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Yerel koddan gelen cihaz olayları.
enum DeviceEvent { callStarted, callEnded }

/// Telefon aramaları (yalnızca iOS, CallKit).
class DeviceEvents {
  static const _channel = EventChannel('fidan/device_events');

  static Stream<DeviceEvent> stream() {
    if (defaultTargetPlatform != TargetPlatform.iOS) {
      return const Stream.empty();
    }
    return _channel.receiveBroadcastStream().map(
      (e) =>
          e == 'callStarted' ? DeviceEvent.callStarted : DeviceEvent.callEnded,
    );
  }
}
