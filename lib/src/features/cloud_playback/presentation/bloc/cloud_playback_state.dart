part of 'cloud_playback_bloc.dart';

enum CloudPlaybackStatus { initial, loading, loaded, playing, paused, stopped, error }

class CloudPlaybackState {
  final CloudPlaybackStatus status;
  final bool isSupported;
  final CloudState? cloudState;
  final List<CloudDayEntity> cloudDays;
  final List<CloudTimePieceEntity> timePieces;
  final List<CloudTimeEventEntity> timeEvents;
  final bool isPlaying;
  final bool isPaused;
  final bool isMuted;
  final bool isVideoReady; // ✅ True when first video frame is rendered (like Local playback)
  final int currentSpeed;
  final int currentTimestamp;
  final int zeroClock;
  final bool isRecording;
  final bool isDownloading;
  final int downloadProgress;
  final bool isTimelineLoading;
  final String? errorMessage;
  final String? lastSnapshotPath;

  const CloudPlaybackState({
    this.status = CloudPlaybackStatus.initial,
    this.isSupported = false,
    this.cloudState,
    this.cloudDays = const [],
    this.timePieces = const [],
    this.timeEvents = const [],
    this.isPlaying = false,
    this.isPaused = false,
    this.isMuted = true,
    this.isVideoReady = false,
    this.currentSpeed = 1,
    this.currentTimestamp = 0,
    this.zeroClock = 0,
    this.isRecording = false,
    this.isDownloading = false,
    this.downloadProgress = 0,
    this.isTimelineLoading = false,
    this.errorMessage,
    this.lastSnapshotPath,
  });

  CloudPlaybackState copyWith({
    CloudPlaybackStatus? status,
    bool? isSupported,
    CloudState? cloudState,
    List<CloudDayEntity>? cloudDays,
    List<CloudTimePieceEntity>? timePieces,
    List<CloudTimeEventEntity>? timeEvents,
    bool? isPlaying,
    bool? isPaused,
    bool? isMuted,
    bool? isVideoReady,
    int? currentSpeed,
    int? currentTimestamp,
    int? zeroClock,
    bool? isRecording,
    bool? isDownloading,
    int? downloadProgress,
    bool? isTimelineLoading,
    String? errorMessage,
    String? lastSnapshotPath,
  }) {
    return CloudPlaybackState(
      status: status ?? this.status,
      isSupported: isSupported ?? this.isSupported,
      cloudState: cloudState ?? this.cloudState,
      cloudDays: cloudDays ?? this.cloudDays,
      timePieces: timePieces ?? this.timePieces,
      timeEvents: timeEvents ?? this.timeEvents,
      isPlaying: isPlaying ?? this.isPlaying,
      isPaused: isPaused ?? this.isPaused,
      isMuted: isMuted ?? this.isMuted,
      isVideoReady: isVideoReady ?? this.isVideoReady,
      currentSpeed: currentSpeed ?? this.currentSpeed,
      currentTimestamp: currentTimestamp ?? this.currentTimestamp,
      zeroClock: zeroClock ?? this.zeroClock,
      isRecording: isRecording ?? this.isRecording,
      isDownloading: isDownloading ?? this.isDownloading,
      downloadProgress: downloadProgress ?? this.downloadProgress,
      isTimelineLoading: isTimelineLoading ?? this.isTimelineLoading,
      errorMessage: errorMessage,
      lastSnapshotPath: lastSnapshotPath ?? this.lastSnapshotPath,
    );
  }

  CloudServiceStatus? get cloudStatus {
    if (cloudState == null) return null;
    return cloudState!.cloudStatus;
  }

  int get currentTimeInDay => currentTimestamp - zeroClock;

  String get formattedCurrentTime {
    final seconds = currentTimeInDay;
    final hours = (seconds ~/ 3600) % 24;
    final minutes = (seconds % 3600) ~/ 60;
    final secs = seconds % 60;
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }
}
