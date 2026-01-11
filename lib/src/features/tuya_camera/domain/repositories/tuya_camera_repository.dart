import 'package:camera_app/src/features/camera_settings/domain/entities/wifi_signal_result.dart';
import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';

abstract class TuyaCameraRepository {
  /// Lấy thông tin chi tiết thiết bị camera theo devId
  Future<TuyaCameraModel?> getDeviceById(String devId);

  /// Lấy danh sách tất cả camera
  Future<List<TuyaCameraModel>> getAllDevices();

  /// Cập nhật thông tin thiết bị
  Future<bool> updateDevice(TuyaCameraModel device);

  /// Xóa thiết bị
  Future<bool> deleteDevice(String devId);

  /// Gửi lệnh DP code xuống native
  Future<bool> setDpValue(String deviceId, String dpCode, bool value);

  /// Lấy đường dẫn thumbnail từ iOS
  Future<String?> getThumbnailPath(String deviceId);

  /// Cập nhật tên thiết bị camera qua native (method channel)
  Future<bool> updateNameDevice(String deviceId, String newName);

  Future<int?> getMotionSensitivity(String devId);
  Future<bool> setMotionSensitivity(String devId, int level);
  Future<bool> setDpJsonValue(Map<String, dynamic> dps, String deviceId);
  Future<String?> getDpJsonValue(String deviceId, String dpCode);

  /// Lấy cường độ tín hiệu WiFi của thiết bị
  Future<WifiSignalResult?> getWifiSignalStrength(String deviceId);

  /// Tạo group mới
  Future<Map<String, dynamic>> createGroup({
    required int homeId,
    required String productId,
    required String name,
    required List<String> deviceIds,
  });

  /// Cập nhật group (add/remove devices)
  Future<bool> updateGroup({required int groupId, required List<String> deviceIds});
  Future<Map<String, dynamic>> addOrUpdateGroup({
    required int homeId,
    required String productId,
    required String name,
    required List<String> deviceIds,
  });
// !================================================= BIZ BUNDLE ==================================================
  /// Lấy danh sách device có thể grouping BizBundle
  Future<Map<String, dynamic>> fetchDeviceListBiz({required int homeId, required String devId});

  /// Xoá group BizBundle
  Future<bool> dismissGroupBiz({required int homeId, required int groupId});

  /// Tạo mới hoặc update group theo BizBundle
  Future<Map<String, dynamic>> createOrUpdateGroupBiz({
    required int homeId,
    required String devId,
    required List<String> deviceIds,
  });

  /// Update group bằng BizBundle (theo groupId)
  Future<Map<String, dynamic>> updateGroupBiz({
    required int homeId,
    required int groupId,
    required List<String> deviceIds,
  });
}
