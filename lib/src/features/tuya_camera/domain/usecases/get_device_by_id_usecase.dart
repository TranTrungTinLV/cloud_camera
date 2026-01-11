import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:flutter/foundation.dart';

class GetDeviceByIdUseCase {
  final TuyaCameraRepository repository;

  GetDeviceByIdUseCase(this.repository);

  /// Lấy thông tin chi tiết thiết bị camera theo devId
  ///
  /// [devId] - ID của thiết bị cần lấy thông tin
  ///
  /// Returns [TuyaCameraModel] nếu tìm thấy, null nếu không tìm thấy
  Future<TuyaCameraModel?> call(String devId) async {
    try {
      return await repository.getDeviceById(devId);
    } catch (e) {
      debugPrint('❌ [GetDeviceByIdUseCase] Error getting device by id: $e');
      return null;
    }
  }
}
