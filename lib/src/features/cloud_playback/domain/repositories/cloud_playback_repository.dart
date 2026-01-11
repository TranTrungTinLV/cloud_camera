import '../entities/cloud_playback_entity.dart';

abstract class CloudPlaybackRepository {
  Future<bool> checkCloudSupport(String deviceId);

  Future<CloudState> fetchCloudState(String deviceId);

  Future<CloudState> loadCloudData(String deviceId);

  Future<List<CloudDayEntity>> reloadCloudDays(String deviceId);

  Future<List<CloudTimePieceEntity>> getCloudTimeline(
      String deviceId, int dayTimestamp);

  Future<List<CloudTimeEventEntity>> getCloudTimeEvents(
    String deviceId,
    int dayTimestamp, {
    int offset = 0,
    int limit = -1,
  });

  Future<void> playCloudVideo({
    required String deviceId,
    required int startTime,
    required int endTime,
    bool isEvent = false,
  });

  Future<void> pauseCloudVideo(String deviceId);

  Future<void> resumeCloudVideo(String deviceId);

  Future<void> stopCloudVideo(String deviceId);

  Future<void> setMute(String deviceId, bool mute);

  Future<bool> isMuted(String deviceId);

  Future<void> startRecord(String deviceId, {String? filePath});

  Future<void> stopRecord(String deviceId);

  Future<void> takeSnapshot(String deviceId,
      {String? filePath, String? thumbnailPath});

  Future<String> downloadCloudVideo({
    required String deviceId,
    required int startTime,
    required int duration,
  });

  Future<void> pauseDownload(String deviceId);

  Future<void> resumeDownload(String deviceId);

  Future<void> cancelDownload(String deviceId);

  Future<void> deleteCloudVideo({
    required String deviceId,
    required int startTime,
    required int duration,
  });

  Future<void> deleteAllDayCloudVideo({
    required String deviceId,
    required int startTime,
    required int duration,
  });

  Future<void> setPlaybackSpeed(String deviceId, int speed);

  Future<void> destroy(String deviceId);
}
