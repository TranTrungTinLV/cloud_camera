import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:flutter/foundation.dart';

class GetAllDevicesUseCase {
  final TuyaCameraRepository repository;

  GetAllDevicesUseCase(this.repository);

  /// Lấy danh sách tất cả thiết bị camera
  ///
  /// Returns [List<TuyaCameraModel>] danh sách thiết bị
  Future<List<TuyaCameraModel>> call() async {
    debugPrint('🔍 [GetAllDevicesUseCase] Bắt đầu lấy danh sách thiết bị');
    try {
      final devices = await repository.getAllDevices();
      debugPrint('✅ [GetAllDevicesUseCase] Lấy được ${devices.length} thiết bị');
      return devices;
    } catch (e) {
      debugPrint('❌ [GetAllDevicesUseCase] Error getting all devices: $e');
      return [];
    }
  }
}
