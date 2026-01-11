import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Interface cho nguồn dữ liệu điều khiển PTZ từ xa
///
/// Định nghĩa các phương thức để lấy thông tin và gửi lệnh điều khiển PTZ
abstract class PtzControlRemoteDataSource {
  Future<Map<String, dynamic>> getDeviceCapabilities(String deviceId);

  Future<void> sendPtzCommand(
    String deviceId,
    String direction,
    String action, {
    int channel = 0,
    int speed = 5,
    int lastTime = 0,
  });
  Future<void> zoomIn(String deviceId);
  Future<void> zoomOut(String deviceId);
  Future<void> zoomStop(String deviceId);
}

class PtzControlRemoteDataSourceImpl implements PtzControlRemoteDataSource {
  static const MethodChannel _channel = MethodChannel('tuya_ptz_control');
  @override
  Future<void> sendPtzCommand(
    String deviceId,
    String direction,
    String action, {
    int channel = 0,
    int speed = 1,
    int lastTime = 300, // 👉 default giữ 300ms
  }) async {
    try {
      if (action == "start") {
        int dirCode = _mapDirectionToTuyaCode(direction);
        _channel.invokeMethod('ptzControl', {
          'devId': deviceId,
          'dpCode': 'ptz_control',
          'value': dirCode, // ví dụ: left
        });

        if (lastTime > 0) {
          // 👉 gửi lệnh stop sau delay
          await Future.delayed(Duration(milliseconds: lastTime));
          await _channel.invokeMethod('ptzStop', {'devId': deviceId});
        }
      } else if (action == "stop") {
        await _channel.invokeMethod('ptzStop', {'devId': deviceId});
      }
    } on PlatformException catch (e) {
      debugPrint("⚠️ PTZ error: ${e.message}");
      rethrow;
    }
  }

  int _mapDirectionToTuyaCode(String direction) {
    switch (direction) {
      case 'up':
        return 0;
      case 'right':
        return 2;
      case 'down':
        return 4;
      case 'left':
        return 6;
      case 'upRight':
        return 1;
      case 'downRight':
        return 3;
      case 'downLeft':
        return 5;
      case 'upLeft':
        return 7;
      // case 'rotate':
      //   return 8;
      default:
        return 0;
    }
  }

  @override
  Future<Map<String, dynamic>> getDeviceCapabilities(String deviceId) async {
    return {"ptz": true, "zoom": true};
  }

  @override
  Future<void> zoomIn(String deviceId) async {
    debugPrint("🔍 Gọi zoomIn");
    await _channel.invokeMethod("zoomControl", {"devId": deviceId, "direction": "in"});
  }

  @override
  Future<void> zoomOut(String deviceId) async {
    debugPrint("🔍 Gọi zoomOut");
    await _channel.invokeMethod("zoomControl", {"devId": deviceId, "direction": "out"});
  }

  @override
  Future<void> zoomStop(String deviceId) async {
    debugPrint("Gọi zoomStop");
    await _channel.invokeMethod("zoomControl", {"devId": deviceId, "direction": "stop"});
  }
}
