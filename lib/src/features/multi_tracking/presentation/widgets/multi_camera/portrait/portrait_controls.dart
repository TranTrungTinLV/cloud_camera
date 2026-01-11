/// -------------------------------------------------------------------------
/// 📁 File: portrait_controls.dart
///
/// ✅ Bottom controls bar cho chế độ portrait
/// - Controls: Screenshot, Record, PTZ, Resolution
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/src/features/multi_tracking/presentation/bloc/multi_camera/multi_camera_bloc.dart';
import 'package:camera_app/src/features/multi_tracking/presentation/widgets/multi_camera/control_actions_handler.dart';
import 'package:camera_app/src/features/multi_tracking/presentation/widgets/multi_camera/multi_camera_controls.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/video_controls/video_controls_bloc.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/video_controls/video_controls_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PortraitControls extends StatelessWidget {
  const PortraitControls({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MultiCameraBloc, MultiCameraState>(
      buildWhen: (previous, current) =>
          previous.resolution != current.resolution ||
          previous.showControls != current.showControls ||
          previous.isPtzActive != current.isPtzActive ||
          previous.selectedCameraIndex != current.selectedCameraIndex,
      builder: (context, multiCameraState) {
        if (!multiCameraState.showControls) {
          return const SizedBox.shrink();
        }

        return MultiCameraControlsWidget(
          isPtzActive: multiCameraState.isPtzActive,
          isLandscape: false,
          onAction: (action) => ControlActionsHandler.handle(context, action),
        );
      },
    );
  }
}
