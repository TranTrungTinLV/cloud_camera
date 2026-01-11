/// -------------------------------------------------------------------------
/// 📁 File: portrait_camera_list.dart
///
/// ✅ Danh sách camera trong chế độ portrait
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/src/features/multi_tracking/presentation/bloc/multi_camera/multi_camera_bloc.dart';
import 'package:camera_app/src/features/multi_tracking/presentation/widgets/multi_camera/landscape/multi_lens_grid_item.dart';
import 'package:camera_app/src/features/multi_tracking/presentation/widgets/multi_camera/multi_camera_item.dart';
import 'package:camera_app/src/features/videos/domain/entities/camera_stream_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PortraitCameraList extends StatelessWidget {
  const PortraitCameraList({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MultiCameraBloc, MultiCameraState>(
      buildWhen:
          (previous, current) =>
              previous.selectedDeviceIds != current.selectedDeviceIds ||
              previous.selectedCameraIndex != current.selectedCameraIndex ||
              previous.snapshotCache != current.snapshotCache ||
              previous.cameraStates != current.cameraStates ||
              previous.activeViewItems != current.activeViewItems,
      builder: (context, state) {
        // Group items by deviceId
        final deviceIds = state.activeViewItems.map((e) => e.deviceId).toSet().toList();
        final count = deviceIds.length;

        return ListView.builder(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
          itemCount: count,
          cacheExtent: 1000,
          addAutomaticKeepAlives: true,
          addRepaintBoundaries: true,
          itemBuilder: (context, index) {
            final deviceId = deviceIds[index];
            final deviceViewItems = state.activeViewItems.where((v) => v.deviceId == deviceId).toList();
            final device = state.allDevices.firstWhere((d) => d.devId == deviceId);
            final globalIndex = state.allDevices.indexOf(device);

            // Determine if this device is selected
            bool isDeviceSelected = false;
            // Map selectedCameraIndex (which is index in flat list activeViewItems) to device
            if (state.selectedCameraIndex != null && state.selectedCameraIndex! < state.activeViewItems.length) {
              final selectedItem = state.activeViewItems[state.selectedCameraIndex!];
              if (selectedItem.deviceId == deviceId) {
                isDeviceSelected = true;
              }
            }

            final cameraState = state.cameraStates[deviceId] ?? CameraStreamState.idle;
            final progress = state.cameraProgress[deviceId];
            final cachedSnapshot = state.snapshotCache[deviceId];

            // Build individual MultiCameraItems for each lens
            final bool isSingleLens = deviceViewItems.length <= 1;
            final lensItems =
                deviceViewItems.map((viewItem) {
                  final originalIndex = state.activeViewItems.indexOf(viewItem);

                  return MultiCameraItem(
                    device: device,
                    index: globalIndex,
                    isSelected: isDeviceSelected,
                    isPortrait: true,
                    isFullscreen: false,
                    streamState: cameraState,
                    loadingProgress: progress,
                    cachedSnapshot: cachedSnapshot,
                    lensIndex: viewItem.lensIndex,
                    lensType: viewItem.lensType,
                    totalLens: deviceViewItems.length,
                    displayName: viewItem.lensName,
                    showBorder: isSingleLens, // Show individual border only if single lens
                    onTap: () {
                      debugPrint('👆 [onTap] Camera index: $originalIndex clicked');
                      context.read<MultiCameraBloc>().add(SelectCameraEvent(originalIndex));
                    },
                    onDoubleTap: () {
                      if (cachedSnapshot != null) {
                        context.read<MultiCameraBloc>().add(
                          ToggleFullscreenEvent(enable: true, cameraIndex: originalIndex),
                        );
                      } else {
                        debugPrint('⚠️ Cannot enter fullscreen: Camera not streaming and no cached snapshot');
                      }
                    },
                    onRetry: () {
                      context.read<MultiCameraBloc>().add(RetryCameraEvent(deviceId));
                    },
                    onVisibilityChanged: (deviceId, isVisible) {
                      context.read<MultiCameraBloc>().add(
                        CameraVisibilityChangedEvent(deviceId: deviceId, isVisible: isVisible),
                      );
                    },
                    onSnapshotCaptured: (deviceId, snapshot) {
                      context.read<MultiCameraBloc>().add(CacheSnapshotEvent(deviceId: deviceId, snapshot: snapshot));
                    },
                  );
                }).toList();

            if (lensItems.isEmpty) return const SizedBox.shrink();

            // 1. Single Lens Case
            if (isSingleLens) {
              return Padding(
                padding: EdgeInsets.only(bottom: 2.h),
                child: AspectRatio(aspectRatio: 16 / 9, child: lensItems.first),
              );
            }

            // 2. Multi Lens Case (>1)
            // Calculate aspect ratio
            // If stacking 2 lenses vertically, height doubles (approx), so ratio roughly halves.
            // 16/9 for 1 lens.
            // 16/18.5 (~0.86) for 2 lenses to allow for divider/border without squishing.
            double aspectRatio = 16 / 9;
            if (lensItems.length == 2) {
              aspectRatio = 16 / 18.5;
            } else if (lensItems.length > 2) {
              // For 3+ lenses (grid), assume closer to square or 16:9 depending on layout
              // Current implementation of _buildMultiLensLayout is 2 rows of items.
              aspectRatio = 16 / 18.5;
            }

            return Padding(
              padding: EdgeInsets.only(bottom: 20.h),
              child: AspectRatio(
                aspectRatio: aspectRatio,
                child: MultiLensGridItem(
                  device: device,
                  lensItems: lensItems,
                  isSelected: isDeviceSelected,
                  isVertical: true, // 🆕 Enable vertical stack for portrait list
                  onTap: () {
                    // Select the first lens (fallback)
                    final firstItemIndex = state.activeViewItems.indexOf(deviceViewItems.first);
                    context.read<MultiCameraBloc>().add(SelectCameraEvent(firstItemIndex));
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }
}
