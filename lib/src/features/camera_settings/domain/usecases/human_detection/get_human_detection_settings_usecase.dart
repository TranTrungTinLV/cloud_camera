import 'package:camera_app/src/features/camera_settings/domain/repositories/human_detection_repository.dart';

// Use case lấy cài đặt phát hiện hình người từ thiết bị
// Tuân theo nguyên tắc thiết kế Clean Architecture
class GetHumanDetectionSettingsUseCase {
  final HumanDetectionRepository repository;

  GetHumanDetectionSettingsUseCase(this.repository);

  // Phương thức call() cho phép sử dụng lớp này như một hàm
  // Tham số: deviceId - ID của thiết bị cần lấy cài đặt
  // Trả về: Map chứa cài đặt phát hiện hình người
  Future<Map<String, dynamic>> call(String deviceId) async {
    return await repository.getHumanDetectionSettings(deviceId);
  }
}
