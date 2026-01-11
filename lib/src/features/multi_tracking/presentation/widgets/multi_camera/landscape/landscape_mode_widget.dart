import 'package:camera_app/src/features/multi_tracking/presentation/widgets/multi_camera/recording_timer_overlay.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/video_controls/video_controls_bloc.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/video_controls/video_controls_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'landscape_controls.dart';
import 'landscape_grid.dart';
import 'landscape_header.dart';
import 'record_button.dart';

/// Widget chính cho chế độ landscape
class LandscapeModeWidget extends StatelessWidget {
  const LandscapeModeWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(color: Colors.black),
        const LandscapeHeader(),
        const Positioned.fill(top: 50, bottom: 80, child: LandscapeGrid()),
        const Positioned(bottom: 16, left: 0, right: 60, child: Center(child: LandscapeControls())),
        const Positioned(right: 16, bottom: 16, child: RecordButton()),
        // Recording Timer Overlay
        BlocBuilder<VideoControlsBloc, VideoControlsState>(
          builder: (context, videoState) {
            if (videoState.isRecording && videoState.videoControl?.recordingStartTime != null) {
              return Positioned(
                top: 60.h,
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
  }
}
