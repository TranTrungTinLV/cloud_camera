import 'package:camera_app/src/features/camera_settings/domain/repositories/motion_detection_repository.dart';

// Use case cập nhật cài đặt phát hiện chuyển động
// Tuân theo nguyên tắc thiết kế Clean Architecture
class UpdateMotionDetectionSettingsUseCase {
  final MotionDetectionRepository repository;

  UpdateMotionDetectionSettingsUseCase(this.repository);

  // Phương thức call() cho phép sử dụng lớp này như một hàm
  // Tham số:
  //   - deviceId: ID của thiết bị cần cập nhật
  //   - channelId: ID kênh của thiết bị
  //   - enabled: Trạng thái bật/tắt tính năng phát hiện chuyển động
  //   - sensitivity: Độ nhạy của tính năng (lowest, lower, low, middle, high, higher, highest)
  // Trả về: true nếu cập nhật thành công, false nếu thất bại
  Future<bool> call(String deviceId, String channelId, {required bool enabled, required String sensitivity}) async {
    return await repository.updateMotionDetectionSettings(
      deviceId,
      channelId,
      enabled: enabled,
      sensitivity: sensitivity,
    );
  }
}
