/// -------------------------------------------------------------------------
/// 📁 File: device_repository.dart
///
/// ✅ Mục đích:
/// Interface repository định nghĩa hợp đồng lấy dữ liệu thiết bị.
///
/// ✅ Flow tổng thể:
/// - Repository cung cấp các hàm lấy danh sách thiết bị và thông tin chi tiết thiết bị.
/// - Implement cụ thể trong lớp kế thừa.
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';

abstract class DeviceRepository {
  /// 👉 Lấy danh sách thiết bị dựa vào SN.

  /// 👉 Lấy thông tin chi tiết của thiết bị theo DID.
  Future<TuyaCameraEntity> getDeviceInfo(String did);
  Future<List<TuyaCameraModel>> getDevices();
  Future<Map<String, dynamic>?> getDeviceById(String devId);

  
}
