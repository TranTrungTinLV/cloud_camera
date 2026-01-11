import 'package:camera_app/src/features/multi_tracking/presentation/bloc/multi_camera/multi_camera_bloc.dart';
import 'package:camera_app/src/features/multi_tracking/presentation/widgets/multi_camera/multi_camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Helper class để mở camera selection dialog
class CameraSelectionHelper {
  static void openDialog(BuildContext context) {
    final state = context.read<MultiCameraBloc>().state;

    CameraSelectionDialog.show(
      context: context,
      allDevices: state.allDevices,
      selectedDeviceIds: state.selectedDeviceIds,
      maxSelection: state.maxCamerasSelection,
      onConfirm: (selectedIds) {
        context.read<MultiCameraBloc>().add(SelectCamerasEvent(selectedIds));
      },
    );
  }
}
