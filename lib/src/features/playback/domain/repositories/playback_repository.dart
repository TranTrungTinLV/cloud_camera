import 'package:camera_app/src/features/alert_message/domain/entities/available_day_entity.dart';
import 'package:camera_app/src/features/playback/domain/entities/playback_control.dart';

abstract class PlaybackRepository {
  Future<void> seekPlayback(String did, int seekTime);
  Future<void> setPlaybackSpeed(String did, int speed);
  Future<void> closePlayback(String did, int channel);
  Future<List<int>> getSupportedSpeeds(String devId);
  Future<AudioRecordPlayBackEntity> getAudioRecordPlayback({
    required String did,
    required int channel,
    required bool isPlayControl,
    required int mute,
  });
  Future<void> pausePlayback(String did);
  Future<void> resumePlayback(String did);

  Future<AvailableDayEntity> getAvailableDays(String devId, int year, int month);

  // Alert message responsibilities moved to alert_message feature
}
