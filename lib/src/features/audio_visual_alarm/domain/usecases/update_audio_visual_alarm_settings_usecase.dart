import 'package:camera_app/src/features/camera_settings/domain/repositories/audio_visual_alarm_repository.dart';

// Use case cập nhật cài đặt báo động âm quang
class UpdateAudioVisualAlarmSettingsUseCase {
  final AudioVisualAlarmRepository repository;

  UpdateAudioVisualAlarmSettingsUseCase(this.repository);

  // Phương thức call() cho phép sử dụng lớp này như một hàm
  // Tham số:
  //   - deviceId: ID của thiết bị cần cập nhật
  //   - isAudioEnabled: Trạng thái bật/tắt tính năng báo động âm thanh
  //   - isFlashingEnabled: Trạng thái bật/tắt tính năng báo động đèn nhấp nháy
  //   - soundType: Loại âm thanh báo động (nếu có hỗ trợ)
  // Trả về: true nếu cập nhật thành công, false nếu thất bại
  Future<bool> call(
    String deviceId, {
    required bool isAudioEnabled,
    required bool isFlashingEnabled,
    String? soundType,
  }) async {
    return await repository.updateAudioVisualAlarmSettings(
      deviceId,
      isAudioEnabled: isAudioEnabled,
      isFlashingEnabled: isFlashingEnabled,
      soundType: soundType,
    );
  }
}
