part of 'playback_bloc.dart';

abstract class PlaybackEvent {}

class FetchPlaybackEvent extends PlaybackEvent {
  final String did;
  final DateTime date;

  FetchPlaybackEvent(this.did, this.date);
}

class StartPlaybackEvent extends PlaybackEvent {
  final String did;
  final int channel;
  final int size;
  final String recordType;
  final String startTime;
  final String endTime;
  final String? cmd;

  StartPlaybackEvent({
    required this.did,
    required this.channel,
    required this.size,
    required this.recordType,
    required this.startTime,
    required this.endTime,
    this.cmd,
  });
}

class PausePlaybackEvent extends PlaybackEvent {
  final String did;
  final bool pause;

  PausePlaybackEvent(this.did, this.pause);
}

class SeekPlaybackEvent extends PlaybackEvent {
  final String did;
  final int seekTime;

  SeekPlaybackEvent(this.did, this.seekTime);
}

class SetSpeedEvent extends PlaybackEvent {
  final String did;
  final int speed;

  SetSpeedEvent(this.did, this.speed);
}

class LoadSupportedSpeedsEvent extends PlaybackEvent {
  final String devId;
  LoadSupportedSpeedsEvent(this.devId);
}

class ClosePlaybackEvent extends PlaybackEvent {
  final String did;
  final int channel;

  ClosePlaybackEvent(this.did, this.channel);
}

class StartLocalRecordingEvent extends PlaybackEvent {
  final String did;
  final int channel;
  final String recordFilePath;
  final bool enableVoice;

  StartLocalRecordingEvent({
    required this.did,
    required this.channel,
    required this.recordFilePath,
    required this.enableVoice,
  });
}

class ForceIFrameEvent extends PlaybackEvent {
  final String did;
  final int channel;

  ForceIFrameEvent({required this.did, required this.channel});
}

class StopLocalRecordingEvent extends PlaybackEvent {
  final String did;

  StopLocalRecordingEvent(this.did);
}

class ToggleAudioPlaybackEvent extends PlaybackEvent {
  final String did;
  final int channel;
  final bool isPlayControl;
  final int mute;

  ToggleAudioPlaybackEvent({required this.did, required this.channel, required this.isPlayControl, required this.mute});
}

class ConvertSnapshotEvent extends PlaybackEvent {
  final Uint8List yuvData;
  final int width;
  final int height;

  ConvertSnapshotEvent({required this.yuvData, required this.width, required this.height});
}

class SetPlaybackSpeedEvent extends PlaybackEvent {
  final String did;
  final int speed;

  SetPlaybackSpeedEvent(this.did, this.speed);
}

class ConfirmPlaybackSpeedEvent extends PlaybackEvent {
  final String did;
  final int channel;
  final int speed;
  ConfirmPlaybackSpeedEvent(this.did, this.channel, this.speed);
}

class LoadAvailableDaysEvent extends PlaybackEvent {
  final String devId;
  final int year;
  final int month;

  LoadAvailableDaysEvent({required this.devId, required this.year, required this.month});
}

class LoadPlaybackSegments extends PlaybackEvent {
  final String devId;
  final DateTime date;
  LoadPlaybackSegments(this.devId, this.date);
}

class ChangePlaybackSpeed extends PlaybackEvent {
  final int speed;
  ChangePlaybackSpeed(this.speed);
}

class SeekToTimestamp extends PlaybackEvent {
  final int timestamp;
  SeekToTimestamp(this.timestamp);
}

// 🔥 New events for P2P status tracking
class UpdateP2PStatusEvent extends PlaybackEvent {
  final PlaybackP2PStatus status;
  final String? deviceId;

  UpdateP2PStatusEvent(this.status, {this.deviceId});
}

class NotifySeekCompletedEvent extends PlaybackEvent {
  final int timestamp;

  NotifySeekCompletedEvent(this.timestamp);
}

class PlaybackFailureEvent extends PlaybackEvent {
  final int errorCode;
  PlaybackFailureEvent(this.errorCode);
}

/// Event to reset playback state (clear errors) for retry
class ResetPlaybackStateEvent extends PlaybackEvent {}

// ============= NEW AUDIO/VIDEO FEATURE EVENTS =============

/// Event to take snapshot from video

/// Event to switch audio output between speaker and earpiece
class SwitchAudioOutputEvent extends PlaybackEvent {
  final String deviceId;
  final bool useSpeaker;

  SwitchAudioOutputEvent({required this.deviceId, required this.useSpeaker});
}

/// Event to set audio effect
class SetAudioEffectEvent extends PlaybackEvent {
  final String deviceId;
  final int effectType;

  SetAudioEffectEvent({required this.deviceId, required this.effectType});
}

/// Event to get video clarity/definition
class GetVideoClarityEvent extends PlaybackEvent {
  final String deviceId;

  GetVideoClarityEvent(this.deviceId);
}

/// Event to set video clarity/definition
class SetVideoClarityEvent extends PlaybackEvent {
  final String deviceId;
  final int clarity;

  SetVideoClarityEvent({required this.deviceId, required this.clarity});
}

/// Event to start two-way talk
class StartTwoWayTalkEvent extends PlaybackEvent {
  final String deviceId;

  StartTwoWayTalkEvent(this.deviceId);
}

/// Event to stop two-way talk
class StopTwoWayTalkEvent extends PlaybackEvent {
  final String deviceId;

  StopTwoWayTalkEvent(this.deviceId);
}

/// Event to get video bitrate
class GetVideoBitRateEvent extends PlaybackEvent {
  final String deviceId;

  GetVideoBitRateEvent(this.deviceId);
}

/// Event to set video rendering features
class SetVideoRenderingEvent extends PlaybackEvent {
  final String deviceId;
  final int? rotation;
  final int? mirror;

  SetVideoRenderingEvent({required this.deviceId, this.rotation, this.mirror});
}

/// Event to enable/disable IVA
class SetIVAEvent extends PlaybackEvent {
  final String deviceId;
  final bool enable;

  SetIVAEvent({required this.deviceId, required this.enable});
}

/// Event to set mute/unmute for playback audio
class SetMuteEvent extends PlaybackEvent {
  final String deviceId;
  final bool mute;

  SetMuteEvent({required this.deviceId, required this.mute});
}
