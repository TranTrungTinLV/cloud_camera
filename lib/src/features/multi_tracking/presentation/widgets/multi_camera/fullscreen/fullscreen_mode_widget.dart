import 'package:camera_app/src/features/multi_tracking/presentation/bloc/multi_camera/multi_camera_bloc.dart';
import 'package:camera_app/src/features/multi_tracking/presentation/widgets/multi_camera/multi_camera.dart';
import 'package:camera_app/src/features/videos/domain/entities/camera_stream_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'preview_strip.dart';

/// Widget fullscreen mode với camera chính và preview strip
class FullscreenModeWidget extends StatelessWidget {
  const FullscreenModeWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MultiCameraBloc, MultiCameraState>(
      buildWhen:
          (previous, current) =>
              previous.fullscreenCameraIndex != current.fullscreenCameraIndex ||
              previous.selectedDeviceIds != current.selectedDeviceIds ||
              previous.snapshotCache != current.snapshotCache ||
              previous.activeViewItems != current.activeViewItems,
      builder: (context, state) {
        if (state.fullscreenCameraIndex >= state.activeViewItems.length) {
          return const SizedBox.shrink();
        }

        final viewItem = state.activeViewItems[state.fullscreenCameraIndex];
        final deviceId = viewItem.deviceId;
        final device = state.allDevices.firstWhere((d) => d.devId == deviceId);
        final globalIndex = state.allDevices.indexOf(device);
        final cameraState = state.cameraStates[deviceId] ?? CameraStreamState.idle;
        final progress = state.cameraProgress[deviceId];
        final cachedSnapshot = state.snapshotCache[deviceId];
        final viewCount = state.activeViewItems.length;

        return Stack(
          fit: StackFit.expand,
          children: [
            Row(
              children: [
                Expanded(
                  flex: 5,
                  child: MultiCameraItem(
                    device: device,
                    index: globalIndex,
                    isSelected: true,
                    isPortrait: false,
                    isFullscreen: true,
                    streamState: cameraState,
                    loadingProgress: progress,
                    cachedSnapshot: cachedSnapshot,
                    lensIndex: viewItem.lensIndex,
                    lensType: viewItem.lensType,
                    totalLens: state.activeViewItems.where((v) => v.deviceId == deviceId).length,
                    displayName: viewItem.lensName,
                    onTap: () {},
                    onRetry: () {
                      context.read<MultiCameraBloc>().add(RetryCameraEvent(deviceId));
                    },
                    onSnapshotCaptured: (deviceId, snapshot) {
                      context.read<MultiCameraBloc>().add(CacheSnapshotEvent(deviceId: deviceId, snapshot: snapshot));
                    },
                  ),
                ),
                if (viewCount > 1) SizedBox(width: 100.w, child: const PreviewStrip()),
              ],
            ),
            Positioned(
              right: viewCount > 1 ? 116.w : 16.w,
              top: 16.h,
              child: GestureDetector(
                onTap: () {
                  context.read<MultiCameraBloc>().add(const ToggleFullscreenEvent(enable: false));
                },
                child: Container(
                  padding: EdgeInsets.all(8.w),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Icon(Icons.grid_view, color: Colors.white, size: 24.sp),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
