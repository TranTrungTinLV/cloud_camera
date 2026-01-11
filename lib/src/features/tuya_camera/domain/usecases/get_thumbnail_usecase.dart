import 'package:flutter/foundation.dart';

import '../repositories/tuya_camera_repository.dart';

class GetThumbnailUseCase {
  final TuyaCameraRepository repository;

  GetThumbnailUseCase(this.repository);

  /// Lấy đường dẫn thumbnail cho device
  ///
  /// [deviceId] - ID của thiết bị
  /// Returns [String?] đường dẫn file thumbnail hoặc null nếu không có
  Future<String?> call(String deviceId) async {
    try {
      return await repository.getThumbnailPath(deviceId);
    } catch (e) {
      debugPrint('❌ [GetThumbnailUseCase] Error getting thumbnail: $e');
      return null;
    }
  }
}
