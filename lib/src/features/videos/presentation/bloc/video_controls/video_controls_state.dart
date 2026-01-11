import 'package:equatable/equatable.dart';

import '../../../domain/entities/multi_view_entities.dart';
import '../../../domain/entities/video_control.dart';
import '../../../domain/entities/video_stream.dart';

class VideoControlsState extends Equatable {
  // Success states for specific actions
  final bool recordSuccess;
  final bool toggleVoiceSuccess;
  final bool toggleTalkSuccess;
  final bool screenshotSuccess;
  final String? screenshotPath; // Đường dẫn ảnh screenshot vừa chụp
  final bool isFavoriteScreenshot;
  // Video stream state
  final VideoStream? videoStream;
  final int videoQuality;
  final List<int> supportedQualities; // 2=SD, 4=HD, 8=UHD from API
  final bool isStreamLoading;
  final String? streamError;
  final bool isFirstFrameRendered;

  // 🔥 AUTO-RECONNECT state
  final bool isReconnecting;
  final String? reconnectMessage;
  final int reconnectAttempt;

  // Video control state
  final VideoControl? videoControl;
  final bool isControlLoading;
  final String? controlError;

  // General state
  final bool isLoading;
  final String? error;
  final String? deviceId;

  // Multi-view state
  final MultiViewState multiViewState;

  const VideoControlsState({
    this.recordSuccess = false,
    this.toggleVoiceSuccess = false,
    this.isFavoriteScreenshot = true,
    this.toggleTalkSuccess = false,
    this.screenshotSuccess = false,
    this.screenshotPath,
    this.videoStream,
    this.videoQuality = 2,
    this.supportedQualities = const [2, 4], // Default SD + HD
    this.isStreamLoading = false,
    this.streamError,
    this.videoControl,
    this.isControlLoading = false,
    this.controlError,
    this.isLoading = false,
    this.error,
    this.deviceId,
    this.isFirstFrameRendered = false,
    this.multiViewState = const MultiViewState(),
    // 🔥 AUTO-RECONNECT defaults
    this.isReconnecting = false,
    this.reconnectMessage,
    this.reconnectAttempt = 0,
  });

  // Initial state
  factory VideoControlsState.initial() {
    return const VideoControlsState();
  }

  // Copy with method
  VideoControlsState copyWith({
    bool? recordSuccess,
    bool? toggleVoiceSuccess,
    bool? toggleTalkSuccess,
    bool? screenshotSuccess,
    String? screenshotPath,
    VideoStream? videoStream,
    int? videoQuality,
    List<int>? supportedQualities,
    bool? isFavoriteScreenshot,
    bool? isStreamLoading,
    bool? isFirstFrameRendered,
    String? streamError,
    VideoControl? videoControl,
    bool? isControlLoading,
    String? controlError,
    bool? isLoading,
    String? error,
    String? deviceId,
    MultiViewState? multiViewState,
    // 🔥 AUTO-RECONNECT
    bool? isReconnecting,
    String? reconnectMessage,
    int? reconnectAttempt,
  }) {
    return VideoControlsState(
      recordSuccess: recordSuccess ?? this.recordSuccess,
      toggleVoiceSuccess: toggleVoiceSuccess ?? this.toggleVoiceSuccess,
      toggleTalkSuccess: toggleTalkSuccess ?? this.toggleTalkSuccess,
      screenshotSuccess: screenshotSuccess ?? this.screenshotSuccess,
      screenshotPath: screenshotPath ?? this.screenshotPath,
      videoStream: videoStream ?? this.videoStream,
      videoQuality: videoQuality ?? this.videoQuality,
      supportedQualities: supportedQualities ?? this.supportedQualities,
      isStreamLoading: isStreamLoading ?? this.isStreamLoading,
      isFirstFrameRendered: isFirstFrameRendered ?? this.isFirstFrameRendered,
      streamError: streamError,
      videoControl: videoControl ?? this.videoControl,
      isControlLoading: isControlLoading ?? this.isControlLoading,
      controlError: controlError,
      isFavoriteScreenshot: isFavoriteScreenshot ?? true,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      deviceId: deviceId ?? this.deviceId,
      multiViewState: multiViewState ?? this.multiViewState,
      // 🔥 AUTO-RECONNECT
      isReconnecting: isReconnecting ?? this.isReconnecting,
      reconnectMessage: reconnectMessage ?? this.reconnectMessage,
      reconnectAttempt: reconnectAttempt ?? this.reconnectAttempt,
    );
  }

  // Convenience getters
  bool get isVoiceEnabled => videoControl?.isVoiceOn ?? false;
  bool get isRecording => videoControl?.isRecording ?? false;
  bool get isSnapShot => videoControl?.isSnapshot ?? false;
  bool get isTalkEnabled => videoControl?.isTalkOn ?? false;
  bool get hasActiveStream => videoStream != null;
  bool get hasAnyLoading => isLoading || isStreamLoading || isControlLoading;
  bool get hasAnyError => error != null || streamError != null || controlError != null;

  @override
  List<Object?> get props => [
    recordSuccess,
    toggleVoiceSuccess,
    toggleTalkSuccess,
    isFavoriteScreenshot,
    screenshotSuccess,
    screenshotPath,
    videoStream,
    videoQuality,
    supportedQualities,
    isStreamLoading,
    isFirstFrameRendered,
    streamError,
    videoControl,
    isControlLoading,
    controlError,
    isLoading,
    error,
    deviceId,
    multiViewState,
    // 🔥 AUTO-RECONNECT
    isReconnecting,
    reconnectMessage,
    reconnectAttempt,
  ];
}

