import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

class PushMessageService {
  static const MethodChannel _channel = MethodChannel('tuya_push_message');

  // Lấy trạng thái tổng thể push
  Future<bool> getPushStatus() async {
    debugPrint('getPushStatus called');
    final result = await _channel.invokeMethod<bool>('getPushStatus');
    debugPrint('getPushStatus result: $result');
    return result ?? false;
  }

  Future<bool> getDevicePushMarketing() async {
    debugPrint('getDevicePushMarketing called');
    final result = await _channel.invokeMethod<bool>('getDevicePushMarketing');
    debugPrint('getDevicePushMarketing result: $result');
    return result ?? false;
  }


  // Bật / tắt push tổng thể
  Future<void> setPushStatus(bool enable) async {
    debugPrint("setPushStatus::::::::::::$enable");
    try {
      await _channel.invokeMethod('setPushStatus', {'enable': enable});
    } catch (e) {
      debugPrint('Error in setPushStatus: $e');
    }
  }
  Future<void> setDevicePushMarketing(bool enable) async {
    debugPrint("setDevicePushMarketing::::::::::::$enable");
    try {
      await _channel.invokeMethod('setDevicePushMarketing', {'enable': enable});
    } catch (e) {
      debugPrint('Error in setPushStatus: $e');
    }
  }


  // Lấy trạng thái cảnh báo thiết bị
  Future<bool> getDevicePushStatus() async {
    final result = await _channel.invokeMethod<bool>('getDevicePushStatus');
    return result ?? false;
  }

  // Bật / tắt cảnh báo thiết bị
  Future<void> setDevicePushStatus(bool enable) async {
    debugPrint("setDevicePushStatus:::::::::$enable");
    await _channel.invokeMethod('setDevicePushStatus', {'enable': enable});
  }

  Future<void> setDeviceStatusSystem(bool enable) async {
    debugPrint("setDeviceStatusSystem:::::::::$enable");
    await _channel.invokeMethod('setDeviceStatusSystem', {'enable': enable});
  }

  Future<bool> getDevicePushStatusSystem() async {
    final result = await _channel.invokeMethod<bool>('getDevicePushStatusSystem');
    return result ?? false;
  }

  // Lấy trạng thái home message (gia đình)
  Future<bool> getFamilyPushStatus() async {
    final result = await _channel.invokeMethod<bool>('getFamilyPushStatus');
    return result ?? false;
  }

  // Bật / tắt home messages
  Future<void> setFamilyPushStatus(bool enable) async {
    debugPrint("setDevicePushStatus:::::::::$enable");
    await _channel.invokeMethod('setFamilyPushStatus', {'enable': enable});
  }
}
