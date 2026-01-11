/// -------------------------------------------------------------------------
/// 📁 File: lib/src/core/services/state_sync_service.dart
///
/// ✅ Mục đích:
/// Service quản lý đồng bộ state giữa các màn hình và khi app lifecycle thay đổi
///
/// ✅ Chức năng chính:
/// - Đồng bộ privacy zone state
/// - Đồng bộ audio visual alarm state
/// - Quản lý stream restoration
/// - Handle app lifecycle events
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/src/features/audio_visual_alarm/presentation/bloc/audio_visual_alarm_bloc.dart';
import 'package:camera_app/src/features/audio_visual_alarm/presentation/bloc/audio_visual_alarm_event.dart';
import 'package:camera_app/src/features/cam_private_mode/presentation/bloc/privacy_zone/privacy_zone_bloc.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/video_controls/video_controls_bloc.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/video_controls/video_controls_event.dart';
import 'package:flutter/foundation.dart';

class StateSyncService {
  StateSyncService._internal();
  static final StateSyncService _instance = StateSyncService._internal();
  factory StateSyncService() => _instance;

  /// Đồng bộ tất cả states cho một device
  static Future<void> syncAllStates({
    required String deviceId,
    required int channel,
    required PrivacyZoneBloc privacyZoneBloc,
    required AudioVisualAlarmBloc audioVisualAlarmBloc,
    required VideoControlsBloc videoControlsBloc,
    bool restoreStream = false,
  }) async {
    try {
      // 1. Sync Privacy Zone State
      await _syncPrivacyZoneState(deviceId, privacyZoneBloc);

      // 2. Sync Audio Visual Alarm State
      await _syncAudioVisualAlarmState(deviceId, audioVisualAlarmBloc);

      // 3. Restore video stream if needed
      if (restoreStream) {
        await _restoreVideoStream(deviceId, channel, videoControlsBloc);
      }
    } catch (e) {
      debugPrint('❌ StateSyncService: Lỗi khi đồng bộ states: $e');
    }
  }

  /// Đồng bộ Privacy Zone state
  static Future<void> _syncPrivacyZoneState(String deviceId, PrivacyZoneBloc privacyZoneBloc) async {
    if (privacyZoneBloc.isClosed) {
      return;
    }

    try {
      privacyZoneBloc.add(LoadPrivacyZoneStatus(deviceId));

      // Wait một chút để bloc xử lý
      await Future.delayed(const Duration(milliseconds: 100));
    } catch (e) {
      debugPrint('❌ Lỗi sync Privacy Zone state: $e');
    }
  }

  /// Đồng bộ Audio Visual Alarm state
  static Future<void> _syncAudioVisualAlarmState(String deviceId, AudioVisualAlarmBloc audioVisualAlarmBloc) async {
    if (audioVisualAlarmBloc.isClosed) {
      return;
    }

    try {
      audioVisualAlarmBloc.add(FetchAudioVisualAlarmSettingsEvent(deviceId: deviceId));

      // Wait một chút để bloc xử lý
      await Future.delayed(const Duration(milliseconds: 100));
    } catch (e) {
      debugPrint('❌ Lỗi sync Audio Visual Alarm state: $e');
    }
  }

  /// Khôi phục video stream
  static Future<void> _restoreVideoStream(String deviceId, int channel, VideoControlsBloc videoControlsBloc) async {
    if (videoControlsBloc.isClosed) {
      return;
    }

    try {
      final currentState = videoControlsBloc.state;

      if (!currentState.hasActiveStream && !currentState.isStreamLoading) {
        videoControlsBloc.add(OpenVideoStreamEvent(deviceId));

        // Wait một chút để stream khởi động
        await Future.delayed(const Duration(milliseconds: 200));
      } else {
        debugPrint('ℹ️  Video stream đã hoạt động, không cần khôi phục');
      }
    } catch (e) {
      debugPrint('❌ Lỗi restore video stream: $e');
    }
  }

  /// Sync state khi quay lại từ màn hình khác
  static Future<void> syncOnScreenReturn({
    required String deviceId,
    required int channel,
    required PrivacyZoneBloc privacyZoneBloc,
    required AudioVisualAlarmBloc audioVisualAlarmBloc,
    required VideoControlsBloc videoControlsBloc,
  }) async {
    await syncAllStates(
      deviceId: deviceId,
      channel: channel,
      privacyZoneBloc: privacyZoneBloc,
      audioVisualAlarmBloc: audioVisualAlarmBloc,
      videoControlsBloc: videoControlsBloc,
      restoreStream: true,
    );
  }

  /// Sync state khi app resume
  static Future<void> syncOnAppResume({
    required String deviceId,
    required int channel,
    required PrivacyZoneBloc privacyZoneBloc,
    required AudioVisualAlarmBloc audioVisualAlarmBloc,
    required VideoControlsBloc videoControlsBloc,
  }) async {
    await syncAllStates(
      deviceId: deviceId,
      channel: channel,
      privacyZoneBloc: privacyZoneBloc,
      audioVisualAlarmBloc: audioVisualAlarmBloc,
      videoControlsBloc: videoControlsBloc,
      restoreStream: true,
    );
  }

  /// Sync chỉ privacy zone state (dùng cho toggle nhanh)
  static Future<void> syncPrivacyZoneOnly({required String deviceId, required PrivacyZoneBloc privacyZoneBloc}) async {
    await _syncPrivacyZoneState(deviceId, privacyZoneBloc);
  }

  /// Sync chỉ audio visual alarm state (dùng cho toggle nhanh)
  static Future<void> syncAudioVisualAlarmOnly({
    required String deviceId,
    required AudioVisualAlarmBloc audioVisualAlarmBloc,
  }) async {
    await _syncAudioVisualAlarmState(deviceId, audioVisualAlarmBloc);
  }

  /// Kiểm tra và đồng bộ định kỳ (có thể dùng cho polling)
  static Future<void> periodicSync({
    required String deviceId,
    required int channel,
    required PrivacyZoneBloc privacyZoneBloc,
    required AudioVisualAlarmBloc audioVisualAlarmBloc,
    required VideoControlsBloc videoControlsBloc,
    Duration interval = const Duration(minutes: 5),
  }) async {
    // Thực hiện sync định kỳ
    while (!privacyZoneBloc.isClosed && !audioVisualAlarmBloc.isClosed && !videoControlsBloc.isClosed) {
      await Future.delayed(interval);

      await syncAllStates(
        deviceId: deviceId,
        channel: channel,
        privacyZoneBloc: privacyZoneBloc,
        audioVisualAlarmBloc: audioVisualAlarmBloc,
        videoControlsBloc: videoControlsBloc,
        restoreStream: false, // Không restore stream trong periodic sync
      );
    }
  }
}
