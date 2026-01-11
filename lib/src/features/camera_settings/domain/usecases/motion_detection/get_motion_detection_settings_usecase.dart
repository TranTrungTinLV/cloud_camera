import 'package:camera_app/src/features/camera_settings/domain/repositories/motion_detection_repository.dart';

// Use case lấy cài đặt phát hiện chuyển động từ thiết bị
// Tuân theo nguyên tắc thiết kế Clean Architecture
class GetMotionDetectionSettingsUseCase {
  final MotionDetectionRepository repository;

  GetMotionDetectionSettingsUseCase(this.repository);

  // Phương thức call() cho phép sử dụng lớp này như một hàm
  // Tham số:
  //   - deviceId: ID của thiết bị cần lấy cài đặt
  //   - channelId: ID kênh của thiết bị
  // Trả về: Map chứa cài đặt phát hiện chuyển động
  Future<Map<String, dynamic>> call(String deviceId, String channelId) async {
    return await repository.getMotionDetectionSettings(deviceId, channelId);
  }
}
