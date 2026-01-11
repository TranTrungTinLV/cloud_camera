/// -------------------------------------------------------------------------
/// 📁 File: portrait_mode_widget.dart
///
/// ✅ Widget chính cho chế độ portrait multi-camera
/// - PTZ overlay hiển thị bên ngoài camera list
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/features/multi_tracking/presentation/bloc/multi_camera/multi_camera_bloc.dart';
import 'package:camera_app/src/features/multi_tracking/presentation/widgets/multi_camera/multi_camera_controls.dart';
import 'package:camera_app/src/features/multi_tracking/presentation/widgets/multi_camera/multi_ptz_overlay.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/ptz_controls/ptz_controls_bloc.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/ptz_controls/ptz_controls_event.dart';
import 'package:camera_app/src/features/multi_tracking/presentation/widgets/multi_camera/recording_timer_overlay.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/video_controls/video_controls_bloc.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/video_controls/video_controls_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'portrait_camera_list.dart';
import 'portrait_controls.dart';
import 'portrait_header.dart';

class PortraitModeWidget extends StatelessWidget {
  const PortraitModeWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final localization = S.of(context)!;

    return BlocConsumer<MultiCameraBloc, MultiCameraState>(
      listenWhen: (previous, current) =>
          previous.isPtzActive != current.isPtzActive || previous.selectedCamera != current.selectedCamera,
      listener: (context, state) {
        // Khởi tạo PtzControlsBloc khi PTZ active
        if (state.isPtzActive && state.selectedCamera != null) {
          context.read<PtzControlsBloc>().add(
            InitializePtzControlsEvent(deviceId: state.selectedCamera!.devId),
          );
        }
      },
      buildWhen: (previous, current) => previous.isPtzActive != current.isPtzActive,
      builder: (context, state) {
        return Stack(
          children: [
            Column(
              children: [
                PortraitHeader(title: localization.mutiple_tracking_title),
                const _CameraCountSubheader(),
                const Expanded(child: PortraitCameraList()),
                const PortraitControls(),
              ],
            ),
            // PTZ Overlay hiển thị bên ngoài
            if (state.isPtzActive && state.selectedCamera != null)
              Positioned.fill(
                child: MultiPtzOverlay(
                  onClose: () {
                    context.read<MultiCameraBloc>().add(
                      CameraControlActionEvent(MultiCameraAction.ptz),
                    );
                  },
                ),
              ),
            // Recording Timer Overlay
            BlocBuilder<VideoControlsBloc, VideoControlsState>(
              builder: (context, videoState) {
                if (videoState.isRecording && videoState.videoControl?.recordingStartTime != null) {
                  return Positioned(
                    top: 100.h,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: RecordingTimerOverlay(
                        recordingStartTime: videoState.videoControl!.recordingStartTime!,
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        );
      },
    );
  }
}

class _CameraCountSubheader extends StatelessWidget {
  const _CameraCountSubheader();

  @override
  Widget build(BuildContext context) {
    final localization = S.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
      child: Row(
        children: [
          Text(localization?.multiple_tracking ?? "", style: TextStyle(fontSize: 14.sp, color: Colors.grey.shade600)),
        ],
      ),
    );
  }
}
