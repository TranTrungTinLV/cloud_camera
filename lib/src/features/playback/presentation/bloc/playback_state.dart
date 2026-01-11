part of 'playback_bloc.dart';

abstract class PlaybackState {}

class PlaybackInitial extends PlaybackState {}

class PlaybackLoading extends PlaybackState {}

class PlaybackLoaded extends PlaybackState {
  final List<PlaybackListEntity> items;
  final bool isPlaying;
  final bool isPaused;

  PlaybackLoaded(this.items, {this.isPlaying = false, this.isPaused = false});
}

class PlaybackError extends PlaybackState {
  final String message;
  final int? errorCode;
  PlaybackError(this.message, {this.errorCode});
}

class PlaybackStarted extends PlaybackState {}

class PlaybackPaused extends PlaybackState {
  final bool isPaused;
  PlaybackPaused(this.isPaused);
}

class PlaybackSeeked extends PlaybackState {
  final DateTime seekTime;

  PlaybackSeeked(this.seekTime);
}

class PlaybackSpeedChanged extends PlaybackState {
  final String speed;
  PlaybackSpeedChanged(this.speed);
}

class PlaybackClosed extends PlaybackState {}

class PlaybackSnapshotSuccess extends PlaybackState {
  final SnapshotEntity snapshot;
  final String msg;
  PlaybackSnapshotSuccess(this.snapshot, this.msg);
}

class PlaybackSnapshotFailure extends PlaybackState {
  final String message;

  PlaybackSnapshotFailure(this.message);
}

class PlaybackSpeedSetSuccess extends PlaybackState {
  final String result;
  PlaybackSpeedSetSuccess(this.result);
}

class PlaybackSpeedConfirmed extends PlaybackState {}

class PlaybackRecordingStarted extends PlaybackState {
  final String msg;
  PlaybackRecordingStarted({required this.msg});
}

class ToggleAudioPlayBackSuccess extends PlaybackState {
  final String msg;
  ToggleAudioPlayBackSuccess({required this.msg});
}

class SupportedSpeedsLoaded extends PlaybackState {
  final List<int> speeds;
  final String speedText;

  SupportedSpeedsLoaded(this.speeds, this.speedText);
}

// 🔥 New states for P2P connection tracking
enum PlaybackP2PStatus { disconnected, connecting, connected, disconnecting }

class PlaybackP2PStatusChanged extends PlaybackState {
  final PlaybackP2PStatus status;
  final String? deviceId;

  PlaybackP2PStatusChanged(this.status, {this.deviceId});
}

class PlaybackSeekCompleted extends PlaybackState {
  final int timestamp;

  PlaybackSeekCompleted(this.timestamp);
}

// ============= NEW AUDIO/VIDEO FEATURE STATES =============

/// State for snapshot taken successfully
class SnapshotTakenSuccess extends PlaybackState {
  final String filePath;
  final String message;
  
  SnapshotTakenSuccess({
    required this.filePath,
    this.message = 'Ảnh đã được lưu',
  });
}

/// State for audio output switched
class AudioOutputSwitched extends PlaybackState {
  final bool isSpeakerMode;
  
  AudioOutputSwitched(this.isSpeakerMode);
}

/// State for audio effect applied
class AudioEffectApplied extends PlaybackState {
  final int effectType;
  
  AudioEffectApplied(this.effectType);
}

/// State for video clarity loaded
class VideoClarityLoaded extends PlaybackState {
  final int clarity;
  
  VideoClarityLoaded(this.clarity);
}

/// State for video clarity changed
class VideoClarityChanged extends PlaybackState {
  final int clarity;
  final String clarityText;
  
  VideoClarityChanged({
    required this.clarity,
    required this.clarityText,
  });
}

/// State for two-way talk started
class TwoWayTalkStarted extends PlaybackState {
  final String message;
  
  TwoWayTalkStarted({
    this.message = 'Đã bắt đầu nói chuyện 2 chiều',
  });
}

/// State for two-way talk stopped
class TwoWayTalkStopped extends PlaybackState {
  final String message;
  
  TwoWayTalkStopped({
    this.message = 'Đã dừng nói chuyện 2 chiều',
  });
}

/// State for video bitrate loaded
class VideoBitRateLoaded extends PlaybackState {
  final double bitRate;
  
  VideoBitRateLoaded(this.bitRate);
}

/// State for video rendering changed
class VideoRenderingChanged extends PlaybackState {
  final int? rotation;
  final int? mirror;
  
  VideoRenderingChanged({
    this.rotation,
    this.mirror,
  });
}

/// State for IVA status changed
class IVAStatusChanged extends PlaybackState {
  final bool isEnabled;
  
  IVAStatusChanged(this.isEnabled);
}

/// State for mute status changed
class MuteStatusChanged extends PlaybackState {
  final bool isMuted;
  final String message;
  
  MuteStatusChanged({
    required this.isMuted,
    required this.message,
  });
}
