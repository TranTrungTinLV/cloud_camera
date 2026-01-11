import 'package:camera_app/src/features/multi_tracking/presentation/bloc/multi_camera/multi_camera_bloc.dart';
import 'package:camera_app/src/features/multi_tracking/presentation/widgets/multi_camera/multi_camera.dart';
import 'package:camera_app/src/features/multi_tracking/presentation/widgets/multi_camera/landscape/multi_lens_grid_item.dart';
import 'package:camera_app/src/features/videos/domain/entities/camera_stream_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Grid view cho các camera trong landscape mode
class LandscapeGrid extends StatelessWidget {
  const LandscapeGrid({super.key});

  @override
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MultiCameraBloc, MultiCameraState>(
      buildWhen:
          (previous, current) =>
              previous.selectedDeviceIds != current.selectedDeviceIds ||
              previous.selectedCameraIndex != current.selectedCameraIndex ||
              previous.snapshotCache != current.snapshotCache ||
              previous.activeViewItems != current.activeViewItems,
      builder: (context, state) {
        // Group items by deviceId
        final deviceIds = state.activeViewItems.map((e) => e.deviceId).toSet().toList();
        final count = deviceIds.length;

        final columns = count <= 1 ? 1 : (count <= 4 ? 2 : (count <= 9 ? 3 : 4));

        return GridView.builder(
          physics: count > 4 ? const AlwaysScrollableScrollPhysics() : const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            childAspectRatio: 16 / 9,
            mainAxisSpacing: 2,
            crossAxisSpacing: 2,
          ),
          addAutomaticKeepAlives: true,
          addRepaintBoundaries: true,
          itemCount: count,
          itemBuilder: (context, index) {
            final deviceId = deviceIds[index];
            final deviceViewItems = state.activeViewItems.where((v) => v.deviceId == deviceId).toList();
            final device = state.allDevices.firstWhere((d) => d.devId == deviceId);
            final globalIndex = state.allDevices.indexOf(device);

            // Determine if this device is selected (if any of its view items corresponds to selectedCameraIndex)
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
                  // Find index in original flat list for tap handling
                  final originalIndex = state.activeViewItems.indexOf(viewItem);

                  return MultiCameraItem(
                    device: device,
                    index: globalIndex,
                    isSelected: isDeviceSelected, // Pass selection state but disable border within item
                    isPortrait: false,
                    isFullscreen: false,
                    streamState: cameraState,
                    loadingProgress: progress,
                    cachedSnapshot: cachedSnapshot,
                    lensIndex: viewItem.lensIndex,
                    lensType: viewItem.lensType,
                    totalLens: deviceViewItems.length,
                    displayName: viewItem.lensName,
                    showBorder: isSingleLens, // Show individual border only if single lens
                    onTap: () => context.read<MultiCameraBloc>().add(SelectCameraEvent(originalIndex)),
                    onDoubleTap: () {
                      if (cachedSnapshot != null || cameraState == CameraStreamState.streaming) {
                         context.read<MultiCameraBloc>().add(ToggleFullscreenEvent(enable: true, cameraIndex: originalIndex));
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

            // Single Lens: Return directly (no wrapper needed for grid cell)
            if (isSingleLens) {
              return lensItems.first;
            }

            // If single lens, wrap in MultiLensGridItem (or MultiCameraItem directly if preferred, but for consistency use MultiLensGridItem or wrapper)
            // Using MultiLensGridItem for consistency and unified border handling
            return MultiLensGridItem(
              device: device,
              lensItems: lensItems,
              isSelected: isDeviceSelected,
              onTap: () {
                 // Select the first lens of this device if tapped on container (fallback)
                 final firstItemIndex = state.activeViewItems.indexOf(deviceViewItems.first);
                 context.read<MultiCameraBloc>().add(SelectCameraEvent(firstItemIndex));
              },
            );
          },
        );
      },
    );
  }
}
