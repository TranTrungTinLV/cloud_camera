// lib/src/features/videos/domains/entities/video_control.dart
/// VideoControl Entity - Core business object for video control features
///
/// This entity represents the state and control capabilities of a camera video stream,
/// including:
/// - PTZ (Pan/Tilt/Zoom) controls and presets
/// - Video streaming quality and status
/// - Audio controls (voice/talk)
/// - Recording and screenshot capabilities
/// - Playback status
///
/// This is part of the domain layer in Clean Architecture and should be
/// independent of any external dependencies or frameworks.
class VideoControl {
  // Stream Control
  final bool isStreamActive;
  final int streamType; // 0: main stream, 1: sub stream
  final int quality; // 0: SD, 1: HD, 2: FullHD, 3: 4K

  // Audio Control
  final bool? isVoiceOn;
  final bool? isTalkOn;
  final int volumeLevel;

  // PTZ Control
  final Map<String, String>? ptzPresets;
  final int? currentPTZCommand;

  // Recording & Screenshot
  final bool isRecording;
  final bool isSnapshot;
  final String? recordingPath;
  final double? recordingStartTime; // Unix timestamp when recording started
  final String? screenshotPath;
  final Map<String, dynamic>? recordingSettings;

  // Playback
  final bool isPlaybackMode;
  final String? playbackFilePath;

  const VideoControl({
    this.isStreamActive = false,
    this.streamType = 0,
    this.quality = 1,
    this.isVoiceOn = false,
    this.isSnapshot = false,
    this.isTalkOn = false,
    this.volumeLevel = 50,
    this.ptzPresets,
    this.currentPTZCommand,
    this.isRecording = false,
    this.recordingPath,
    this.recordingStartTime,
    this.screenshotPath,
    this.recordingSettings,
    this.isPlaybackMode = false,
    this.playbackFilePath,
  });

  VideoControl copyWith({
    bool? isStreamActive,
    int? streamType,
    int? quality,
    bool? isVoiceOn,
    bool? isTalkOn,
    bool? isSnapshot,
    int? volumeLevel,
    Map<String, String>? ptzPresets,
    int? currentPTZCommand,
    bool? isRecording,
    String? recordingPath,
    double? recordingStartTime,
    String? screenshotPath,
    Map<String, dynamic>? recordingSettings,
    bool? isPlaybackMode,
    String? playbackFilePath,
  }) {
    return VideoControl(
      isStreamActive: isStreamActive ?? this.isStreamActive,
      streamType: streamType ?? this.streamType,
      quality: quality ?? this.quality,
      isVoiceOn: isVoiceOn ?? this.isVoiceOn,
      isSnapshot: isSnapshot ?? this.isSnapshot,
      isTalkOn: isTalkOn ?? this.isTalkOn,
      volumeLevel: volumeLevel ?? this.volumeLevel,
      ptzPresets: ptzPresets ?? this.ptzPresets,
      currentPTZCommand: currentPTZCommand ?? this.currentPTZCommand,
      isRecording: isRecording ?? this.isRecording,
      recordingPath: recordingPath ?? this.recordingPath,
      recordingStartTime: recordingStartTime ?? this.recordingStartTime,
      screenshotPath: screenshotPath ?? this.screenshotPath,
      recordingSettings: recordingSettings ?? this.recordingSettings,
      isPlaybackMode: isPlaybackMode ?? this.isPlaybackMode,
      playbackFilePath: playbackFilePath ?? this.playbackFilePath,
    );
  }
}
