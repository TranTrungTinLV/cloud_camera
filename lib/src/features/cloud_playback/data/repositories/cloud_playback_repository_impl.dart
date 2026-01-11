import '../../domain/entities/cloud_playback_entity.dart';
import '../../domain/repositories/cloud_playback_repository.dart';
import '../datasources/cloud_playback_remote_data_source.dart';

class CloudPlaybackRepositoryImpl implements CloudPlaybackRepository {
  final CloudPlaybackRemoteDataSource remoteDataSource;

  CloudPlaybackRepositoryImpl({required this.remoteDataSource});

  @override
  Future<bool> checkCloudSupport(String deviceId) {
    return remoteDataSource.checkCloudSupport(deviceId);
  }

  @override
  Future<CloudState> fetchCloudState(String deviceId) {
    return remoteDataSource.fetchCloudState(deviceId);
  }

  @override
  Future<CloudState> loadCloudData(String deviceId) {
    return remoteDataSource.loadCloudData(deviceId);
  }

  @override
  Future<List<CloudDayEntity>> reloadCloudDays(String deviceId) {
    return remoteDataSource.reloadCloudDays(deviceId);
  }

  @override
  Future<List<CloudTimePieceEntity>> getCloudTimeline(String deviceId, int dayTimestamp) {
    return remoteDataSource.getCloudTimeline(deviceId, dayTimestamp);
  }

  @override
  Future<List<CloudTimeEventEntity>> getCloudTimeEvents(
    String deviceId,
    int dayTimestamp, {
    int offset = 0,
    int limit = -1,
  }) {
    return remoteDataSource.getCloudTimeEvents(deviceId, dayTimestamp, offset: offset, limit: limit);
  }

  @override
  Future<void> playCloudVideo({
    required String deviceId,
    required int startTime,
    required int endTime,
    bool isEvent = false,
  }) {
    return remoteDataSource.playCloudVideo(
      deviceId: deviceId,
      startTime: startTime,
      endTime: endTime,
      isEvent: isEvent,
    );
  }

  @override
  Future<void> pauseCloudVideo(String deviceId) {
    return remoteDataSource.pauseCloudVideo(deviceId);
  }

  @override
  Future<void> resumeCloudVideo(String deviceId) {
    return remoteDataSource.resumeCloudVideo(deviceId);
  }

  @override
  Future<void> stopCloudVideo(String deviceId) {
    return remoteDataSource.stopCloudVideo(deviceId);
  }

  @override
  Future<void> setMute(String deviceId, bool mute) {
    return remoteDataSource.setMute(deviceId, mute);
  }

  @override
  Future<bool> isMuted(String deviceId) {
    return remoteDataSource.isMuted(deviceId);
  }

  @override
  Future<void> startRecord(String deviceId, {String? filePath}) {
    return remoteDataSource.startRecord(deviceId, filePath: filePath);
  }

  @override
  Future<void> stopRecord(String deviceId) {
    return remoteDataSource.stopRecord(deviceId);
  }

  @override
  Future<void> takeSnapshot(String deviceId, {String? filePath, String? thumbnailPath}) {
    return remoteDataSource.takeSnapshot(deviceId, filePath: filePath, thumbnailPath: thumbnailPath);
  }

  @override
  Future<String> downloadCloudVideo({
    required String deviceId,
    required int startTime,
    required int duration,
    String? filePath,
  }) {
    return remoteDataSource.downloadCloudVideo(deviceId: deviceId, startTime: startTime, duration: duration);
  }

  @override
  Future<void> pauseDownload(String deviceId) {
    return remoteDataSource.pauseDownload(deviceId);
  }

  @override
  Future<void> resumeDownload(String deviceId) {
    return remoteDataSource.resumeDownload(deviceId);
  }

  @override
  Future<void> cancelDownload(String deviceId) {
    return remoteDataSource.cancelDownload(deviceId);
  }

  @override
  Future<void> deleteCloudVideo({required String deviceId, required int startTime, required int duration}) {
    return remoteDataSource.deleteCloudVideo(deviceId: deviceId, startTime: startTime, duration: duration);
  }

  @override
  Future<void> deleteAllDayCloudVideo({required String deviceId, required int startTime, required int duration}) {
    return remoteDataSource.deleteAllDayCloudVideo(deviceId: deviceId, startTime: startTime, duration: duration);
  }

  @override
  Future<void> setPlaybackSpeed(String deviceId, int speed) {
    return remoteDataSource.setPlaybackSpeed(deviceId, speed);
  }

  @override
  Future<void> destroy(String deviceId) {
    return remoteDataSource.destroy(deviceId);
  }
}
