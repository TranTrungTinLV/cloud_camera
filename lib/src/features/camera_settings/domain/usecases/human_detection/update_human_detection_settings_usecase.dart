import 'package:camera_app/src/features/camera_settings/domain/repositories/human_detection_repository.dart';

// Use case cập nhật cài đặt phát hiện hình người
// Tuân theo nguyên tắc thiết kế Clean Architecture
class UpdateHumanDetectionSettingsUseCase {
  final HumanDetectionRepository repository;

  UpdateHumanDetectionSettingsUseCase(this.repository);

  // Phương thức call() cho phép sử dụng lớp này như một hàm
  // Tham số:
  //   - deviceId: ID của thiết bị cần cập nhật
  //   - enabled: Trạng thái bật/tắt tính năng phát hiện hình người
  //   - sensitivity: Độ nhạy của tính năng (low, middle, high)
  // Trả về: true nếu cập nhật thành công, false nếu thất bại
  Future<bool> call(String deviceId, {required bool enabled, required String sensitivity}) async {
    return await repository.updateHumanDetectionSettings(deviceId, enabled: enabled, sensitivity: sensitivity);
  }
}
