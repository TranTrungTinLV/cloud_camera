import 'package:camera_app/src/features/camera_settings/data/datasources/audio_visual_alarm_data_source.dart';
import 'package:camera_app/src/features/camera_settings/domain/repositories/audio_visual_alarm_repository.dart';

// Triển khai repository cho tính năng báo động âm quang
// Lớp này kết nối giữa tầng use case và tầng nguồn dữ liệu
class AudioVisualAlarmRepositoryImpl implements AudioVisualAlarmRepository {
  final AudioVisualAlarmDataSource dataSource;

  AudioVisualAlarmRepositoryImpl(this.dataSource);

  // Lấy cài đặt báo động âm quang từ thiết bị thông qua datasource
  @override
  Future<Map<String, dynamic>> getAudioVisualAlarmSettings(String deviceId) async {
    return await dataSource.getAudioVisualAlarmSettings(deviceId);
  }

  // Cập nhật cài đặt báo động âm quang thông qua datasource
  @override
  Future<bool> updateAudioVisualAlarmSettings(
    String deviceId, {
    required bool isAudioEnabled,
    required bool isFlashingEnabled,
    String? soundType,
  }) async {
    return await dataSource.updateAudioVisualAlarmSettings(
      deviceId,
      isAudioEnabled: isAudioEnabled,
      isFlashingEnabled: isFlashingEnabled,
      soundType: soundType,
    );
  }
}
