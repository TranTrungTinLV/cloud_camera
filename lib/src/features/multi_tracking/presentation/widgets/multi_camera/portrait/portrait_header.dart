import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/multi_tracking/presentation/bloc/multi_camera/multi_camera_bloc.dart';
import 'package:camera_app/src/features/multi_tracking/presentation/widgets/multi_camera/camera_selection_helper.dart';
import 'package:camera_app/src/features/videos/domain/entities/camera_stream_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Header cho chế độ portrait với back button và action buttons
class PortraitHeader extends StatelessWidget {
  final String title;

  const PortraitHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        children: [
          Expanded(
            // <<<<<<< playback_5
            //             child: GestureDetector(
            //               child:  Icon(Icons.arrow_back_ios,color: AppTheme.getPrimaryColor(context),), onTap: () => Navigator.pop(context)),
            // =======
            child: GestureDetector(
              child: Icon(Icons.arrow_back_ios, color: AppTheme.lightPrimaryColor),
              onTap: () => Navigator.pop(context),
            ),
            // >>>>>>> tuya_sdk
          ),
          Expanded(
            flex: 2,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.add_box_outlined),
                  onPressed: () => CameraSelectionHelper.openDialog(context),
                ),
                BlocBuilder<MultiCameraBloc, MultiCameraState>(
                  builder: (context, state) {
                    final index = state.selectedCameraIndex;
                    final selectedCamera = state.selectedCamera;

                    // Kiểm tra xem có camera được chọn không
                    final hasSelectedCamera = index != null && selectedCamera != null;

                    // Kiểm tra xem camera có đang streaming hoặc có snapshot không
                    bool canEnterFullscreen = false;
                    if (hasSelectedCamera) {
                      final deviceId = selectedCamera.devId;
                      final cameraState = state.cameraStates[deviceId];
                      final hasSnapshot = state.snapshotCache.containsKey(deviceId);

                      // Allow if streaming OR has cached snapshot
                      canEnterFullscreen = cameraState == CameraStreamState.streaming || hasSnapshot;
                    }

                    return IconButton(
                      icon: Icon(Icons.fullscreen, color: canEnterFullscreen ? null : Colors.grey),
                      onPressed:
                          canEnterFullscreen
                              ? () {
                                context.read<MultiCameraBloc>().add(
                                  ToggleFullscreenEvent(enable: true, cameraIndex: index),
                                );
                              }
                              : null,
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
