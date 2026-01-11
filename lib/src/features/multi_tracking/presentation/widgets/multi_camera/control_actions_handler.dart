/// -------------------------------------------------------------------------
/// 📁 File: control_actions_handler.dart
///
/// ✅ Handler xử lý các control actions cho multi-camera
/// - Gọi trực tiếp UseCases từ VideoControlsBloc
/// - Controls: Screenshot, Record, Talk, Voice, PTZ, Resolution
/// -------------------------------------------------------------------------
library;

import 'dart:io';

import 'package:camera_app/src/core/utils/request_permission.dart';
import 'package:camera_app/src/features/multi_tracking/presentation/bloc/multi_camera/multi_camera_bloc.dart';
import 'package:camera_app/src/features/multi_tracking/presentation/widgets/multi_camera/multi_camera_controls.dart';
import 'package:camera_app/src/features/videos/domain/entities/camera_stream_state.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/video_controls/video_controls_bloc.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/video_controls/video_controls_event.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:permission_handler/permission_handler.dart';

class ControlActionsHandler {
  static Future<void> handle(BuildContext context, MultiCameraAction action) async {
    final multiCameraBloc = context.read<MultiCameraBloc>();
    final videoControlsBloc = context.read<VideoControlsBloc>();
    final state = multiCameraBloc.state;

    final selectedCamera = state.selectedCamera;
    if (selectedCamera == null) {
      return;
    }

    final deviceId = selectedCamera.devId;

    try {
      switch (action) {
        case MultiCameraAction.screenshot:
          videoControlsBloc.add(TakeScreenshotEvent(deviceId, 0, false));
          break;

        case MultiCameraAction.record:
          debugPrint("record::::");

          final isRecording = videoControlsBloc.state.isRecording;

          videoControlsBloc.add(ToggleRecordingEvent(deviceId, !isRecording));
          break;

        case MultiCameraAction.talk:
          debugPrint("Gọi talk $deviceId");
          if (Platform.isAndroid) {
            final granted = await requestPermission(permission: Permission.microphone);
            if (!granted) {
              debugPrint("❌ Microphone permission denied");
              return;
            }
          }
          final isTalkEnabled = videoControlsBloc.state.isTalkEnabled;
          videoControlsBloc.add(ToggleTalkEvent(deviceId, !isTalkEnabled));
          break;

        case MultiCameraAction.voice:
          final isVoiceEnabled = videoControlsBloc.state.isVoiceEnabled;
          videoControlsBloc.add(ToggleVoiceEvent(deviceId, !isVoiceEnabled));
          break;

        case MultiCameraAction.ptz:
          multiCameraBloc.add(CameraControlActionEvent(action));
          break;

        case MultiCameraAction.resolution:
          _showResolutionPicker(context, deviceId, videoControlsBloc, multiCameraBloc);
          break;

        case MultiCameraAction.fullscreen:
           // Fix: Check if can enter fullscreen (stream or cache)
           final cameraState = state.cameraStates[deviceId];
           final hasSnapshot = state.snapshotCache.containsKey(deviceId);
           if (cameraState == CameraStreamState.streaming || hasSnapshot) {
              multiCameraBloc.add(ToggleFullscreenEvent(enable: true));
           } else {
             debugPrint('⚠️ Cannot enter fullscreen: Camera not ready');
           }
          break;
      }
    } catch (e) {
      debugPrint('❌ [ControlActions] Error: $e');
    }
  }

  static void _showResolutionPicker(
    BuildContext context,
    String deviceId,
    VideoControlsBloc videoControlsBloc,
    MultiCameraBloc multiCameraBloc,
  ) {
    showModalBottomSheet(
      context: context,
      builder:
          (ctx) => Container(
            padding: EdgeInsets.all(16.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  title: const Text('HD (720p)'),
                  leading: const Icon(Icons.hd),
                  onTap: () async {
                    Navigator.pop(ctx);
                    try {
                      videoControlsBloc.add(SetVideoQualityEvent(deviceId, 4));
                      multiCameraBloc.add(const ChangeResolutionEvent('HD'));
                    } catch (e) {}
                  },
                ),
                ListTile(
                  title: const Text('SD (480p)'),
                  leading: const Icon(Icons.sd),
                  onTap: () async {
                    Navigator.pop(ctx);
                    try {
                      videoControlsBloc.add(SetVideoQualityEvent(deviceId, 2));
                      multiCameraBloc.add(const ChangeResolutionEvent('SD'));
                    } catch (e) {}
                  },
                ),
              ],
            ),
          ),
    );
  }
}
