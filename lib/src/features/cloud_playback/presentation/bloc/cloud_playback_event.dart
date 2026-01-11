part of 'cloud_playback_bloc.dart';

abstract class CloudPlaybackEvent {}

class CheckCloudSupportEvent extends CloudPlaybackEvent {
  final String deviceId;
  CheckCloudSupportEvent(this.deviceId);
}

class LoadCloudDataEvent extends CloudPlaybackEvent {
  final String deviceId;
  LoadCloudDataEvent(this.deviceId);
}

class ReloadCloudDaysEvent extends CloudPlaybackEvent {
  final String deviceId;
  ReloadCloudDaysEvent(this.deviceId);
}

class LoadCloudTimelineEvent extends CloudPlaybackEvent {
  final String deviceId;
  final int dayTimestamp;
  LoadCloudTimelineEvent(this.deviceId, this.dayTimestamp);
}

class LoadCloudTimeEventsEvent extends CloudPlaybackEvent {
  final String deviceId;
  final int dayTimestamp;
  final int offset;
  final int limit;
  LoadCloudTimeEventsEvent(
    this.deviceId,
    this.dayTimestamp, {
    this.offset = 0,
    this.limit = -1,
  });
}

class PlayCloudVideoEvent extends CloudPlaybackEvent {
  final String deviceId;
  final int startTime;
  final int endTime;
  final bool isEvent;
  PlayCloudVideoEvent({
    required this.deviceId,
    required this.startTime,
    required this.endTime,
    this.isEvent = false,
  });
}

class PauseCloudVideoEvent extends CloudPlaybackEvent {
  final String deviceId;
  PauseCloudVideoEvent(this.deviceId);
}

class ResumeCloudVideoEvent extends CloudPlaybackEvent {
  final String deviceId;
  ResumeCloudVideoEvent(this.deviceId);
}

class StopCloudVideoEvent extends CloudPlaybackEvent {
  final String deviceId;
  StopCloudVideoEvent(this.deviceId);
}

/// Seek to a specific timestamp in cloud video
/// This will stop current playback and restart from new position
class SeekCloudVideoEvent extends CloudPlaybackEvent {
  final String deviceId;
  final int timestamp; // Unix timestamp (seconds)
  final int endTime; // End of day or segment end
  SeekCloudVideoEvent({
    required this.deviceId,
    required this.timestamp,
    required this.endTime,
  });
}

class SetCloudMuteEvent extends CloudPlaybackEvent {
  final String deviceId;
  final bool mute;
  SetCloudMuteEvent(this.deviceId, this.mute);
}

class SetCloudPlaybackSpeedEvent extends CloudPlaybackEvent {
  final String deviceId;
  final int speed;
  SetCloudPlaybackSpeedEvent(this.deviceId, this.speed);
}

class DownloadCloudVideoEvent extends CloudPlaybackEvent {
  final String deviceId;
  final int startTime;
  final int duration;

  DownloadCloudVideoEvent({
    required this.deviceId,
    required this.startTime,
    required this.duration,
  });
}

class CancelCloudDownloadEvent extends CloudPlaybackEvent {
  final String deviceId;
  CancelCloudDownloadEvent(this.deviceId);
}

class DeleteCloudVideoEvent extends CloudPlaybackEvent {
  final String deviceId;
  final int startTime;
  final int duration;
  DeleteCloudVideoEvent({
    required this.deviceId,
    required this.startTime,
    required this.duration,
  });
}

class StartCloudRecordEvent extends CloudPlaybackEvent {
  final String deviceId;
  final String? filePath;
  StartCloudRecordEvent(this.deviceId, {this.filePath});
}

class StopCloudRecordEvent extends CloudPlaybackEvent {
  final String deviceId;
  StopCloudRecordEvent(this.deviceId);
}

class TakeCloudSnapshotEvent extends CloudPlaybackEvent {
  final String deviceId;
  final String? filePath;
  TakeCloudSnapshotEvent(this.deviceId, {this.filePath});
}

class UpdateCloudPlaybackTimeEvent extends CloudPlaybackEvent {
  final int timestamp;
  final int zeroClock;
  final bool isFirstTick; // ✅ True when this is the first tick (video ready)
  UpdateCloudPlaybackTimeEvent(this.timestamp, this.zeroClock, {this.isFirstTick = false});
}

class DestroyCloudPlaybackEvent extends CloudPlaybackEvent {
  final String deviceId;
  DestroyCloudPlaybackEvent(this.deviceId);
}

// Internal events for native state updates
class _NativePlaybackStateEvent extends CloudPlaybackEvent {
  final bool isPlaying;
  final bool isPaused;
  final CloudPlaybackStatus status;
  _NativePlaybackStateEvent({
    required this.isPlaying,
    required this.isPaused,
    required this.status,
  });
}

class _NativeDownloadProgressEvent extends CloudPlaybackEvent {
  final int progress;
  final bool isDownloading;
  final String? errorMessage;
  _NativeDownloadProgressEvent({
    required this.progress,
    required this.isDownloading,
    this.errorMessage,
  });
}

class _NativeMuteChangedEvent extends CloudPlaybackEvent {
  final bool isMuted;
  _NativeMuteChangedEvent(this.isMuted);
}

class _NativeSpeedChangedEvent extends CloudPlaybackEvent {
  final int speed;
  _NativeSpeedChangedEvent(this.speed);
}

class _NativeRecordStateEvent extends CloudPlaybackEvent {
  final bool isRecording;
  _NativeRecordStateEvent(this.isRecording);
}

class _NativeSnapshotTakenEvent extends CloudPlaybackEvent {
  final String filePath;
  _NativeSnapshotTakenEvent(this.filePath);
}
