import 'package:camera_app/src/features/camera_settings/domain/entities/wifi_signal_result.dart';
import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:flutter/foundation.dart';

class TuyaCameraRepositoryImpl implements TuyaCameraRepository {
  final TuyaCameraRemoteDataSource remoteDataSource;

  TuyaCameraRepositoryImpl(this.remoteDataSource);

  @override
  Future<TuyaCameraModel?> getDeviceById(String devId) async {
    try {
      debugPrint('🔍 [TuyaCameraRepositoryImpl] Getting device by id: $devId');

      final deviceModel = await remoteDataSource.getDeviceById(devId);
      if (deviceModel != null) {
        return deviceModel;
      }

      debugPrint('❌ [TuyaCameraRepositoryImpl] Device not found: $devId');
      return null;
    } catch (e) {
      debugPrint('❌ [TuyaCameraRepositoryImpl] Error getting device by id: $e');
      return null;
    }
  }

  @override
  Future<List<TuyaCameraModel>> getAllDevices() async {
    try {
      debugPrint('🔍 [TuyaCameraRepositoryImpl] Getting all devices');

      final deviceModels = await remoteDataSource.getAllDevices();
      return deviceModels;
    } catch (e) {
      debugPrint('❌ [TuyaCameraRepositoryImpl] Error getting all devices: $e');
      return [];
    }
  }

  @override
  Future<bool> updateDevice(TuyaCameraEntity device) async {
    try {
      debugPrint('🔍 [TuyaCameraRepositoryImpl] Updating device: ${device.devId}');

      // final deviceModel = TuyaCameraModel.fromEntity(device);
      // final result = await remoteDataSource.updateDevice(deviceModel);

      // if (result) {
      //   debugPrint('✅ [TuyaCameraRepositoryImpl] Successfully updated device: ${device.name}');
      // } else {
      //   debugPrint('❌ [TuyaCameraRepositoryImpl] Failed to update device: ${device.name}');
      // }

      return true;
    } catch (e) {
      debugPrint('❌ [TuyaCameraRepositoryImpl] Error updating device: $e');
      return false;
    }
  }

  @override
  Future<bool> deleteDevice(String devId) async {
    try {
      debugPrint('🔍 [TuyaCameraRepositoryImpl] Deleting device: $devId');

      final result = await remoteDataSource.deleteDevice(devId);
      return result;
    } catch (e) {
      debugPrint('❌ [TuyaCameraRepositoryImpl] Error deleting device: $e');
      return false;
    }
  }

  @override
  Future<bool> setDpValue(String deviceId, String dpCode, dynamic value) async {
    return await remoteDataSource.setDpValue(deviceId, dpCode, value);
  }

  @override
  Future<String?> getThumbnailPath(String deviceId) async {
    return await remoteDataSource.getThumbnailPath(deviceId);
  }

  @override
  Future<bool> updateNameDevice(String deviceId, String newName) async {
    return await remoteDataSource.updateNameDevice(deviceId, newName);
  }

  @override
  Future<int?> getMotionSensitivity(String devId) async {
    debugPrint('gọi getMotionSensitivity');
    return await remoteDataSource.getMotionSensitivity(devId);
  }

  @override
  Future<bool> setMotionSensitivity(String devId, int level) async {
    debugPrint('gọi setMotionSensitivity');

    return await remoteDataSource.setMotionSensitivity(devId, level);
  }

  @override
  Future<bool> setDpJsonValue(Map<String, dynamic> dps, String deviceId) async {
    return await remoteDataSource.setDpJsonValue(dps, deviceId);
  }

  @override
  Future<String?> getDpJsonValue(String deviceId, String dpCode) async {
    return await remoteDataSource.getDpJsonValue(deviceId, dpCode);
  }

  @override
  Future<WifiSignalResult?> getWifiSignalStrength(String deviceId) async {
    return await remoteDataSource.getWifiSignalStrength(deviceId);
  }

  /// Tạo group mới
  @override
  Future<Map<String, dynamic>> createGroup({
    required int homeId,
    required String productId,
    required String name,
    required List<String> deviceIds,
  }) {
    return remoteDataSource.createGroup(homeId: homeId, productId: productId, name: name, deviceIds: deviceIds);
  }

  /// Cập nhật group (add/remove devices)
  @override
  Future<bool> updateGroup({required int groupId, required List<String> deviceIds}) {
    return remoteDataSource.updateGroup(groupId: groupId, deviceIds: deviceIds);
  }

  @override
  Future<Map<String, dynamic>> addOrUpdateGroup({
    required int homeId,
    required String productId,
    required String name,
    required List<String> deviceIds,
  }) {
    return remoteDataSource.addOrUpdateGroup(homeId: homeId, productId: productId, name: name, deviceIds: deviceIds);
  }

  // !================================================= BIZ BUNDLE ==================================================
  /// Lấy danh sách device có thể grouping BizBundle
  @override
  Future<Map<String, dynamic>> fetchDeviceListBiz({required int homeId, required String devId}) {
    return remoteDataSource.fetchDeviceListBiz(homeId: homeId, devId: devId);
  }

  /// Xoá group BizBundle
  @override
  Future<bool> dismissGroupBiz({required int homeId, required int groupId}) {
    return remoteDataSource.dismissGroupBiz(homeId: homeId, groupId: groupId);
  }

  /// Tạo mới hoặc update group theo BizBundle
  @override
  Future<Map<String, dynamic>> createOrUpdateGroupBiz({
    required int homeId,
    required String devId,
    required List<String> deviceIds,
  }) {
    return remoteDataSource.createOrUpdateGroupBiz(homeId: homeId, devId: devId, deviceIds: deviceIds);
  }

  /// Update group bằng BizBundle (theo groupId)
  @override
  Future<Map<String, dynamic>> updateGroupBiz({
    required int homeId,
    required int groupId,
    required List<String> deviceIds,
  }) {
    return remoteDataSource.updateGroupBiz(homeId: homeId, groupId: groupId, deviceIds: deviceIds);
  }
}
