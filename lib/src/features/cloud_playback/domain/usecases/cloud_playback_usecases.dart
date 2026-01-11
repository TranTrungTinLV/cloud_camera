import '../entities/cloud_playback_entity.dart';
import '../repositories/cloud_playback_repository.dart';

class CheckCloudSupportUseCase {
  final CloudPlaybackRepository repository;

  CheckCloudSupportUseCase(this.repository);

  Future<bool> call(String deviceId) {
    return repository.checkCloudSupport(deviceId);
  }
}

class FetchCloudStateUseCase {
  final CloudPlaybackRepository repository;

  FetchCloudStateUseCase(this.repository);

  Future<CloudState> call(String deviceId) {
    return repository.fetchCloudState(deviceId);
  }
}

class LoadCloudDataUseCase {
  final CloudPlaybackRepository repository;

  LoadCloudDataUseCase(this.repository);

  Future<CloudState> call(String deviceId) {
    return repository.loadCloudData(deviceId);
  }
}

class ReloadCloudDaysUseCase {
  final CloudPlaybackRepository repository;

  ReloadCloudDaysUseCase(this.repository);

  Future<List<CloudDayEntity>> call(String deviceId) {
    return repository.reloadCloudDays(deviceId);
  }
}

class GetCloudTimelineUseCase {
  final CloudPlaybackRepository repository;

  GetCloudTimelineUseCase(this.repository);

  Future<List<CloudTimePieceEntity>> call(String deviceId, int dayTimestamp) {
    return repository.getCloudTimeline(deviceId, dayTimestamp);
  }
}

class GetCloudTimeEventsUseCase {
  final CloudPlaybackRepository repository;

  GetCloudTimeEventsUseCase(this.repository);

  Future<List<CloudTimeEventEntity>> call(
    String deviceId,
    int dayTimestamp, {
    int offset = 0,
    int limit = -1,
  }) {
    return repository.getCloudTimeEvents(
      deviceId,
      dayTimestamp,
      offset: offset,
      limit: limit,
    );
  }
}

class PlayCloudVideoUseCase {
  final CloudPlaybackRepository repository;

  PlayCloudVideoUseCase(this.repository);

  Future<void> call({
    required String deviceId,
    required int startTime,
    required int endTime,
    bool isEvent = false,
  }) {
    return repository.playCloudVideo(
      deviceId: deviceId,
      startTime: startTime,
      endTime: endTime,
      isEvent: isEvent,
    );
  }
}

class PauseCloudVideoUseCase {
  final CloudPlaybackRepository repository;

  PauseCloudVideoUseCase(this.repository);

  Future<void> call(String deviceId) {
    return repository.pauseCloudVideo(deviceId);
  }
}

class ResumeCloudVideoUseCase {
  final CloudPlaybackRepository repository;

  ResumeCloudVideoUseCase(this.repository);

  Future<void> call(String deviceId) {
    return repository.resumeCloudVideo(deviceId);
  }
}

class StopCloudVideoUseCase {
  final CloudPlaybackRepository repository;

  StopCloudVideoUseCase(this.repository);

  Future<void> call(String deviceId) {
    return repository.stopCloudVideo(deviceId);
  }
}

class SetCloudMuteUseCase {
  final CloudPlaybackRepository repository;

  SetCloudMuteUseCase(this.repository);

  Future<void> call(String deviceId, bool mute) {
    return repository.setMute(deviceId, mute);
  }
}

class DownloadCloudVideoUseCase {
  final CloudPlaybackRepository repository;

  DownloadCloudVideoUseCase(this.repository);

  Future<String> call({
    required String deviceId,
    required int startTime,
    required int duration,
  }) {
    return repository.downloadCloudVideo(
      deviceId: deviceId,
      startTime: startTime,
      duration: duration,
    );
  }
}

class CancelCloudDownloadUseCase {
  final CloudPlaybackRepository repository;

  CancelCloudDownloadUseCase(this.repository);

  Future<void> call(String deviceId) {
    return repository.cancelDownload(deviceId);
  }
}


class DeleteCloudVideoUseCase {
  final CloudPlaybackRepository repository;

  DeleteCloudVideoUseCase(this.repository);

  Future<void> call({
    required String deviceId,
    required int startTime,
    required int duration,
  }) {
    return repository.deleteCloudVideo(
      deviceId: deviceId,
      startTime: startTime,
      duration: duration,
    );
  }
}

class SetCloudPlaybackSpeedUseCase {
  final CloudPlaybackRepository repository;

  SetCloudPlaybackSpeedUseCase(this.repository);

  Future<void> call(String deviceId, int speed) {
    return repository.setPlaybackSpeed(deviceId, speed);
  }
}

class DestroyCloudPlaybackUseCase {
  final CloudPlaybackRepository repository;

  DestroyCloudPlaybackUseCase(this.repository);

  Future<void> call(String deviceId) {
    return repository.destroy(deviceId);
  }
}

class StartCloudRecordUseCase {
  final CloudPlaybackRepository repository;

  StartCloudRecordUseCase(this.repository);

  Future<void> call(String deviceId, {String? filePath}) {
    return repository.startRecord(deviceId, filePath: filePath);
  }
}

class StopCloudRecordUseCase {
  final CloudPlaybackRepository repository;

  StopCloudRecordUseCase(this.repository);

  Future<void> call(String deviceId) {
    return repository.stopRecord(deviceId);
  }
}

class TakeCloudSnapshotUseCase {
  final CloudPlaybackRepository repository;

  TakeCloudSnapshotUseCase(this.repository);

  Future<void> call(String deviceId, {String? filePath, String? thumbnailPath}) {
    return repository.takeSnapshot(deviceId,
        filePath: filePath, thumbnailPath: thumbnailPath);
  }
}
