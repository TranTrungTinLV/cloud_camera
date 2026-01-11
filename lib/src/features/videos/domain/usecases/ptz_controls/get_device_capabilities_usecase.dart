import 'package:camera_app/src/features/videos/domain/repositories/ptz_control_repository.dart';
import 'package:flutter/foundation.dart';

import '../../../data/models/device_capabilities.dart';

/// Use case để lấy thông tin khả năng của thiết bị camera
///
/// Lớp này giao tiếp với repository để lấy thông tin về các tính năng
/// mà camera hỗ trợ như PTZ, motor, và các chức năng nâng cao khác
class GetDeviceCapabilitiesUseCase {
  final PtzControlRepository _repository;

  GetDeviceCapabilitiesUseCase(this._repository);

  /// Lấy thông tin khả năng của thiết bị
  ///
  /// [deviceId] là ID duy nhất của thiết bị camera
  /// Trả về đối tượng [DeviceCapabilities] chứa thông tin về khả năng của thiết bị
  Future<DeviceCapabilities> call(String deviceId) async {
    try {
      return await _repository.getDeviceCapabilities(deviceId);
    } catch (e) {
      debugPrint('Lỗi khi lấy thông tin thiết bị: $e');
      // Trả về đối tượng mặc định nếu có lỗi
      return DeviceCapabilities();
    }
  }
}
