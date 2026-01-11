import 'package:flutter/foundation.dart';

import '../entities/tuya_camera_entity.dart';
import '../usecases/get_all_devices_usecase.dart';
import '../usecases/get_device_by_id_usecase.dart';

/// Service để các feature khác có thể gọi các chức năng của Tuya Camera
class TuyaCameraService {
  final GetDeviceByIdUseCase getDeviceByIdUseCase;
  final GetAllDevicesUseCase getAllDevicesUseCase;

  TuyaCameraService({required this.getDeviceByIdUseCase, required this.getAllDevicesUseCase});

  /// Lấy thông tin chi tiết thiết bị camera theo devId
  ///
  /// [devId] - ID của thiết bị cần lấy thông tin
  ///
  /// Returns [TuyaCameraEntity] nếu tìm thấy, null nếu không tìm thấy
  Future<TuyaCameraEntity?> getDeviceById(String devId) async {
    try {
      debugPrint('🔍 [TuyaCameraService] Getting device by id: $devId');
      final device = await getDeviceByIdUseCase(devId);

      if (device != null) {
        debugPrint('✅ [TuyaCameraService] Successfully got device: ${device.name}');
      } else {
        debugPrint('❌ [TuyaCameraService] Device not found: $devId');
      }

      return device;
    } catch (e) {
      debugPrint('❌ [TuyaCameraService] Error getting device by id: $e');
      return null;
    }
  }

  /// Lấy danh sách tất cả thiết bị camera
  ///
  /// Returns [List<TuyaCameraEntity>] danh sách thiết bị
  Future<List<TuyaCameraEntity>> getAllDevices() async {
    try {
      debugPrint('🔍 [TuyaCameraService] Getting all devices');
      final devices = await getAllDevicesUseCase();
      debugPrint('✅ [TuyaCameraService] Successfully got ${devices.length} devices');
      return devices;
    } catch (e) {
      debugPrint('❌ [TuyaCameraService] Error getting all devices: $e');
      return [];
    }
  }

  /// Kiểm tra thiết bị có online không
  ///
  /// [devId] - ID của thiết bị cần kiểm tra
  ///
  /// Returns [bool] true nếu thiết bị online, false nếu offline hoặc không tìm thấy
  Future<bool> isDeviceOnline(String devId) async {
    try {
      final device = await getDeviceById(devId);
      return device?.isOnline ?? false;
    } catch (e) {
      debugPrint('❌ [TuyaCameraService] Error checking device online status: $e');
      return false;
    }
  }

  /// Lấy thông tin DPS của thiết bị
  ///
  /// [devId] - ID của thiết bị
  ///
  /// Returns [Map<String, dynamic>] thông tin DPS hoặc empty map nếu không tìm thấy
  Future<Map<String, dynamic>> getDeviceDps(String devId) async {
    try {
      final device = await getDeviceById(devId);
      return device?.dps ?? <String, dynamic>{};
    } catch (e) {
      debugPrint('❌ [TuyaCameraService] Error getting device DPS: $e');
      return <String, dynamic>{};
    }
  }

  /// Lấy thông tin DP Codes của thiết bị
  ///
  /// [devId] - ID của thiết bị
  ///
  /// Returns [Map<String, dynamic>] thông tin DP Codes hoặc null nếu không tìm thấy
  Future<Map<String, dynamic>?> getDeviceDpCodes(String devId) async {
    try {
      final device = await getDeviceById(devId);
      return device?.dpCodes;
    } catch (e) {
      debugPrint('❌ [TuyaCameraService] Error getting device DP Codes: $e');
      return null;
    }
  }
}
