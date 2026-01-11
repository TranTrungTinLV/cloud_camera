import 'package:camera_app/src/features/audio_visual_alarm/data/datasources/audio_visual_alarm_data_source.dart';
import 'package:camera_app/src/features/audio_visual_alarm/domain/entities/audio_visual_alarm_entity.dart';
import 'package:camera_app/src/features/audio_visual_alarm/domain/repositories/audio_visual_alarm_repository.dart';

class AudioVisualAlarmRepositoryImpl implements AudioVisualAlarmRepository {
  final AudioVisualAlarmDataSource dataSource;

  AudioVisualAlarmRepositoryImpl(this.dataSource);

  @override
  AudioVisualAlarmEntity getSettings() {
    return dataSource.getSettings();
  }

  @override
  void updateSettings(AudioVisualAlarmEntity settings) {
    dataSource.updateSettings(settings);
  }
}
