import 'package:camera_app/src/features/camera_settings/domain/repositories/detection_time_repository.dart';

// Use case để cập nhật cài đặt thời gian phát hiện
class UpdateDetectionTimeSettingsUseCase {
  final DetectionTimeRepository _repository;

  UpdateDetectionTimeSettingsUseCase(this._repository);

  // Phương thức gọi thực hiện chức năng use case
  Future<bool> call(
    String deviceId, {
    required bool eveningModeEnabled,
    required bool dayTimeModeEnabled,
    required Map<String, dynamic>? customTimeSettings,
  }) async {
    return await _repository.updateDetectionTimeSettings(
      deviceId,
      eveningModeEnabled: eveningModeEnabled,
      dayTimeModeEnabled: dayTimeModeEnabled,
      customTimeSettings: customTimeSettings,
    );
  }
}
