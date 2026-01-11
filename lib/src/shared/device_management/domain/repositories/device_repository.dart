/// -------------------------------------------------------------------------
/// 📁 device_repository.dart
///
/// ✅ Mục đích:
/// Repository interface cho device management operations.
/// Định nghĩa contract cho tất cả operations liên quan đến thiết bị.
/// -------------------------------------------------------------------------
library;

import '../entities/auth_result_entity.dart';

/// Repository interface cho device operations
abstract class DeviceRepository {
  /// Xác thực thiết bị với P2P version 1
  Future<AuthResultEntity> authenticateV1({required String deviceId, required String sessionId});

  /// Xác thực thiết bị với P2P version 2
  Future<AuthResultEntity> authenticateV2({required String deviceId, required String sessionId});

  /// Gửi thông tin device tới server
  Future<Map<String, dynamic>> sendDeviceInfo({
    required String sessionToken,
    required String deviceId,
    required Map<String, dynamic> deviceInfo,
  });

  /// Lấy trạng thái contacts từ server
  Future<Map<String, dynamic>> getContactsState({required String sessionToken});

  /// Lấy danh sách thiết bị từ server
  // Future<List<DeviceEntity>> getDeviceList({required String sessionToken});

  /// Kiểm tra ownership của thiết bị
  Future<bool> checkDeviceOwnership({required String sessionToken, required String deviceId});

  /// Thêm thiết bị vào account
  Future<bool> addDeviceToAccount({
    required String sessionToken,
    required String deviceId,
    required String deviceAlias,
  });

  /// Thiết lập kết nối P2P
  Future<bool> establishP2PConnection({required String deviceId, required String ipAddress, required int port});
}
