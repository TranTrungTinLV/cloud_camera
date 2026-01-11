import 'package:camera_app/src/features/audio_visual_alarm/domain/entities/audio_visual_alarm_entity.dart';

abstract class AudioVisualAlarmDataSource {
  AudioVisualAlarmEntity getSettings();
  void updateSettings(AudioVisualAlarmEntity settings);
}

class AudioVisualAlarmDataSourceImpl implements AudioVisualAlarmDataSource {
  // Lưu trữ trong memory, có thể thay bằng SharedPreferences sau
  AudioVisualAlarmEntity _currentSettings = const AudioVisualAlarmEntity(
    isAudioEnabled: false,
    isFlashingEnabled: false,
  );

  @override
  AudioVisualAlarmEntity getSettings() {
    return _currentSettings;
  }

  @override
  void updateSettings(AudioVisualAlarmEntity settings) {
    _currentSettings = settings;
    // TODO: Lưu vào SharedPreferences hoặc API
  }
}
