/// -------------------------------------------------------------------------
/// 📁 File: device_remote_data_source.dart
///
/// ✅ Mục đích:
/// Datasource giả lập lấy dữ liệu thiết bị từ API.
///
/// ✅ Flow tổng thể:
/// - Thực hiện fetch danh sách thiết bị.
/// - Hiện tại đang giả lập delay và trả về dữ liệu mẫu.
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

abstract class DeviceRemoteDataSource {
  Future<List<TuyaCameraModel>> getDevicesFromTuya();
  Future<Map<String, dynamic>?> getDeviceById(String devId);
}

class DeviceRemoteDataSourceImpl implements DeviceRemoteDataSource {
  //  ! Get Device
  // final MethodChannel _channel = const MethodChannel('tuya_home');
  static const MethodChannel _channel = MethodChannel('tuya_home');
  @override
  Future<List<TuyaCameraModel>> getDevicesFromTuya() async {
    try {
      return [];
    } catch (e, stack) {
      debugPrint("❌ Error getDevicesFromTuya: $e");
      debugPrintStack(stackTrace: stack);
      return [];
    }
  }

  @override
  Future<Map<String, dynamic>?> getDeviceById(String devId) async {
    try {
      // debugPrint('🔍 [Flutter] Calling native method getDeviceById...');
      final result = await _channel.invokeMethod("getDeviceById", {"devId": devId});

      debugPrint('🔍 [Flutter] Native result type: ${result.runtimeType}');
      // debugPrint('🔍 [Flutter] Native result: $result');

      if (result is Map) {
        final parsed = Map<String, dynamic>.from(result);
        return parsed;
      } else {
        debugPrint("⚠️ Expected Map, received: ${result.runtimeType}");
        return null;
      }
    } catch (e) {
      debugPrint("❌ Error getDeviceById: $e");
      return null;
    }
  }
}
