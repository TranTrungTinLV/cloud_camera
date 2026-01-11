// lib/src/features/videos/data/models/video_control_model.dart
/// Model đại diện cho trạng thái điều khiển video
///
/// Mở rộng từ Entity VideoControl, bổ sung các phương thức để chuyển đổi
/// giữa JSON và Model
library;

import '../../domain/entities/video_control.dart';

class VideoControlModel extends VideoControl {
  VideoControlModel({
    super.isStreamActive,
    super.streamType,
    super.quality,
    super.isVoiceOn,
    super.isSnapshot,
    super.isTalkOn,
    super.volumeLevel,
    super.ptzPresets,
    super.currentPTZCommand,
    super.isRecording,
    super.recordingPath,
    super.recordingStartTime,
    super.screenshotPath,
    super.recordingSettings,
    super.isPlaybackMode,
    super.playbackFilePath,
  });

  factory VideoControlModel.fromJson(Map<String, dynamic> json) {
    return VideoControlModel(
      isVoiceOn: json['isVoiceOn'] ?? false,
      quality: json['quality'] ?? 1,
      screenshotPath: json['screenshotPath'],
      isRecording: json['isRecording'] ?? false,
      recordingPath: json['recordingPath'],
      recordingStartTime: json['recordingStartTime'] != null
          ? (json['recordingStartTime'] as num).toDouble()
          : null,
      isTalkOn: json['isTalkOn'] ?? false,
      isSnapshot: json['isSnapshot'] ?? false,
      // Thêm các trạng thái khác để đảm bảo đầy đủ
      isStreamActive: json['isStreamActive'] ?? false,
      streamType: json['streamType'] ?? 0,
      volumeLevel: json['volumeLevel'] ?? 50,
      ptzPresets: json['ptzPresets'] != null ? Map<String, String>.from(json['ptzPresets']) : null,
      currentPTZCommand: json['currentPTZCommand'],
      recordingSettings:
          json['recordingSettings'] != null ? Map<String, dynamic>.from(json['recordingSettings']) : null,
      isPlaybackMode: json['isPlaybackMode'] ?? false,
      playbackFilePath: json['playbackFilePath'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'isStreamActive': isStreamActive,
      'streamType': streamType,
      'quality': quality,
      'isVoiceOn': isVoiceOn,
      'isTalkOn': isTalkOn,
      'isSnapshot': isSnapshot,
      'volumeLevel': volumeLevel,
      'ptzPresets': ptzPresets,
      'currentPTZCommand': currentPTZCommand,
      'isRecording': isRecording,
      'recordingPath': recordingPath,
      'recordingStartTime': recordingStartTime,
      'screenshotPath': screenshotPath,
      'recordingSettings': recordingSettings,
      'isPlaybackMode': isPlaybackMode,
      'playbackFilePath': playbackFilePath,
    };
  }

  factory VideoControlModel.fromEntity(VideoControl entity) {
    return VideoControlModel(
      isStreamActive: entity.isStreamActive,
      streamType: entity.streamType,
      quality: entity.quality,
      isVoiceOn: entity.isVoiceOn,
      isTalkOn: entity.isTalkOn,
      volumeLevel: entity.volumeLevel,
      isSnapshot: entity.isSnapshot,
      ptzPresets: entity.ptzPresets,
      currentPTZCommand: entity.currentPTZCommand,
      isRecording: entity.isRecording,
      recordingPath: entity.recordingPath,
      recordingStartTime: entity.recordingStartTime,
      screenshotPath: entity.screenshotPath,
      recordingSettings: entity.recordingSettings,
      isPlaybackMode: entity.isPlaybackMode,
      playbackFilePath: entity.playbackFilePath,
    );
  }
}
