// lib/src/features/videos/presentation/bloc/unified_video_controls/unified_video_controls_event.dart

import 'package:equatable/equatable.dart';

abstract class VideoControlsEvent extends Equatable {
  const VideoControlsEvent();

  @override
  List<Object?> get props => [];
}

// Video stream events (from VideoBloc)
class OpenVideoStreamEvent extends VideoControlsEvent {
  final String devId;
  // final int channel;

  const OpenVideoStreamEvent(this.devId);

  @override
  List<Object?> get props => [devId];
}

class CloseVideoStreamEvent extends VideoControlsEvent {
  final String deviceId;
  final int channel;

  const CloseVideoStreamEvent(this.deviceId, this.channel);

  @override
  List<Object?> get props => [deviceId, channel];
}

class SetVideoQualityEvent extends VideoControlsEvent {
  final String deviceId;
  final int quality;

  const SetVideoQualityEvent(this.deviceId, this.quality);

  @override
  List<Object?> get props => [deviceId, quality];
}

class VideoStreamErrorEvent extends VideoControlsEvent {
  final String message;

  VideoStreamErrorEvent(this.message);
}

class FirstFrameRenderedEvent extends VideoControlsEvent {
  const FirstFrameRenderedEvent();

  @override
  List<Object?> get props => [];
}

// 🔥 AUTO-RECONNECT events
class LiveReconnectingEvent extends VideoControlsEvent {
  final String reason;
  final int attempt;
  final int maxAttempts;

  const LiveReconnectingEvent({
    required this.reason,
    this.attempt = 1,
    this.maxAttempts = 5,
  });

  @override
  List<Object?> get props => [reason, attempt, maxAttempts];
}

class LiveReconnectedEvent extends VideoControlsEvent {
  const LiveReconnectedEvent();

  @override
  List<Object?> get props => [];
}

class LiveConnectionFailedEvent extends VideoControlsEvent {
  final String message;

  const LiveConnectionFailedEvent(this.message);

  @override
  List<Object?> get props => [message];
}

class FetchVideoQualityEvent extends VideoControlsEvent {
  final String deviceId;
  const FetchVideoQualityEvent(this.deviceId);
}

// Video control events (from VideoControlBloc)
class ToggleVoiceEvent extends VideoControlsEvent {
  final String deviceId;
  final bool enable;

  const ToggleVoiceEvent(this.deviceId, this.enable);

  @override
  List<Object?> get props => [deviceId, enable];
}

class ToggleRecordingEvent extends VideoControlsEvent {
  final String deviceId;
  final bool enable;

  const ToggleRecordingEvent(this.deviceId, this.enable);

  @override
  List<Object?> get props => [deviceId, enable];
}

class ToggleTalkEvent extends VideoControlsEvent {
  final String deviceId;
  final bool enable;

  const ToggleTalkEvent(this.deviceId, this.enable);

  @override
  List<Object?> get props => [deviceId, enable];
}

class TakeScreenshotEvent extends VideoControlsEvent {
  final String deviceId;
  final int channel;
  final bool? isFavorite;
  const TakeScreenshotEvent(this.deviceId, this.channel, this.isFavorite);

  @override
  List<Object?> get props => [deviceId, channel, isFavorite];
}

class ClearScreenshotPreviewEvent extends VideoControlsEvent {}

// Initialize event
class InitializeUnifiedControlsEvent extends VideoControlsEvent {
  final String deviceId;

  const InitializeUnifiedControlsEvent(this.deviceId);

  @override
  List<Object?> get props => [deviceId];
}

// Reset event
class ResetUnifiedControlsEvent extends VideoControlsEvent {
  const ResetUnifiedControlsEvent();
}

// Reset success flags event
class ResetSuccessStateEvent extends VideoControlsEvent {
  const ResetSuccessStateEvent();
}

// Multi-view events
class CheckMultiViewSupportEvent extends VideoControlsEvent {
  final String deviceId;

  const CheckMultiViewSupportEvent(this.deviceId);

  @override
  List<Object?> get props => [deviceId];
}

class EnableMultiViewEvent extends VideoControlsEvent {
  final bool enable;

  const EnableMultiViewEvent(this.enable);

  @override
  List<Object?> get props => [enable];
}

class SwapVideoStreamsEvent extends VideoControlsEvent {
  const SwapVideoStreamsEvent();
}

class UpdatePipPositionEvent extends VideoControlsEvent {
  final double dx;
  final double dy;

  const UpdatePipPositionEvent(this.dx, this.dy);

  @override
  List<Object?> get props => [dx, dy];
}

class DisconnectAllEvent extends VideoControlsEvent {
  const DisconnectAllEvent();
}

