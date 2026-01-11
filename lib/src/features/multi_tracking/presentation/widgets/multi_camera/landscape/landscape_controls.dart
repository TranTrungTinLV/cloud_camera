/// -------------------------------------------------------------------------
/// 📁 File: landscape_controls.dart
///
/// ✅ Controls bar cho landscape mode
/// - Controls: Screenshot, Record, PTZ, Resolution
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/src/features/multi_tracking/presentation/bloc/multi_camera/multi_camera_bloc.dart';
import 'package:camera_app/src/features/multi_tracking/presentation/widgets/multi_camera/control_actions_handler.dart';
import 'package:camera_app/src/features/multi_tracking/presentation/widgets/multi_camera/multi_camera_controls.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LandscapeControls extends StatelessWidget {
  const LandscapeControls({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MultiCameraBloc, MultiCameraState>(
      buildWhen:
          (previous, current) =>
              previous.isPtzActive != current.isPtzActive ||
              previous.resolution != current.resolution ||
              previous.selectedCameraIndex != current.selectedCameraIndex,
      builder: (context, multiCameraState) {
        return MultiCameraControlsWidget(
          isPtzActive: multiCameraState.isPtzActive,
          // resolution: multiCameraState.resolution,
          isLandscape: true,
          hasPtzSupport: multiCameraState.selectedCameraIndex != null,
          onAction: (action) => ControlActionsHandler.handle(context, action),
        );
      },
    );
  }
}
