import 'package:flutter/services.dart';

abstract class MotionTrackingDataSource {
  Future<String> sendCommand(String did, String cmd);
}

class MotionTrackingDataSourceImpl implements MotionTrackingDataSource {
  static const _channel = MethodChannel('motion_tracking_channel');

  @override
  Future<String> sendCommand(String did, String cmd) async {
    return await _channel.invokeMethod('sendCommand', {'did': did, 'cmd': cmd});
  }
}
