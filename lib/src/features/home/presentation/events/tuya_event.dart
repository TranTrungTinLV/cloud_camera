import 'package:flutter/services.dart';

class TuyaDeviceEvents {
  static const EventChannel _eventChannel = EventChannel('tuya_device_pairing_event');

  static Stream<Map<String, dynamic>> get deviceEvents {
    return _eventChannel.receiveBroadcastStream().map((event) => Map<String, dynamic>.from(event));
  }
}


