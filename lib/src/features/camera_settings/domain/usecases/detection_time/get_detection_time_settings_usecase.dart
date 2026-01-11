import 'package:camera_app/src/features/camera_settings/domain/repositories/detection_time_repository.dart';

// Use case để lấy cài đặt thời gian phát hiện
class GetDetectionTimeSettingsUseCase {
  final DetectionTimeRepository _repository;

  GetDetectionTimeSettingsUseCase(this._repository);

  // Phương thức gọi thực hiện chức năng use case
  Future<Map<String, dynamic>> call(String deviceId) async {
    return await _repository.getDetectionTimeSettings(deviceId);
  }
}
