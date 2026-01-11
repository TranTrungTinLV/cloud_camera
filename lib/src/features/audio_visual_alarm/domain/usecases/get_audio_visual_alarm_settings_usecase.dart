import 'package:camera_app/src/features/camera_settings/domain/repositories/audio_visual_alarm_repository.dart';

// Use case lấy cài đặt báo động âm quang từ thiết bị
class GetAudioVisualAlarmSettingsUseCase {
  final AudioVisualAlarmRepository repository;

  GetAudioVisualAlarmSettingsUseCase(this.repository);

  // Phương thức call() cho phép sử dụng lớp này như một hàm
  // Tham số: deviceId - ID của thiết bị cần lấy cài đặt
  // Trả về: Map chứa cài đặt báo động âm quang
  Future<Map<String, dynamic>> call(String deviceId) async {
    return await repository.getAudioVisualAlarmSettings(deviceId);
  }
}
