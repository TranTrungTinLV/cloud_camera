import 'package:camera_app/src/features/audio_visual_alarm/domain/entities/audio_visual_alarm_entity.dart';

abstract class AudioVisualAlarmRepository {
  AudioVisualAlarmEntity getSettings();
  void updateSettings(AudioVisualAlarmEntity settings);
}
