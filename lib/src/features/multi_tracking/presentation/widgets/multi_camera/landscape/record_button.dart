import 'package:camera_app/src/features/videos/presentation/bloc/video_controls/video_controls_bloc.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/video_controls/video_controls_event.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/video_controls/video_controls_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Nút record tròn ở góc phải landscape mode
class RecordButton extends StatelessWidget {
  const RecordButton({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<VideoControlsBloc, VideoControlsState>(
      buildWhen: (previous, current) => previous.isRecording != current.isRecording,
      builder: (context, state) {
        final isRecording = state.isRecording;
        return GestureDetector(
          onTap: () {
             final deviceId = context.read<VideoControlsBloc>().state.deviceId;
             if (deviceId != null) {
               context.read<VideoControlsBloc>().add(ToggleRecordingEvent(deviceId, !isRecording));
             }
          },
          child: Container(
            width: 50.w,
            height: 50.w,
            decoration: BoxDecoration(
              color: isRecording ? Colors.red : Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
            ),
            child: Icon(Icons.videocam, color: isRecording ? Colors.white : Colors.grey.shade700, size: 24.sp),
          ),
        );
      },
    );
  }
}
