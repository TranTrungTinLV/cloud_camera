import 'package:camera_app/src/features/multi_tracking/presentation/bloc/multi_camera/multi_camera_bloc.dart';
import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:camera_app/src/features/videos/domain/entities/camera_stream_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Preview strip bên phải fullscreen mode
class PreviewStrip extends StatelessWidget {
  const PreviewStrip({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MultiCameraBloc, MultiCameraState>(
      buildWhen:
          (previous, current) =>
              previous.fullscreenCameraIndex != current.fullscreenCameraIndex ||
              previous.selectedDeviceIds != current.selectedDeviceIds ||
              previous.activeViewItems != current.activeViewItems,
      builder: (context, state) {
        return Container(
          color: Colors.black,
          child: ListView.builder(
            itemCount: state.activeViewItems.length,
            itemBuilder: (context, index) {
              if (index == state.fullscreenCameraIndex) {
                return const SizedBox.shrink();
              }

              final viewItem = state.activeViewItems[index];
              final deviceId = viewItem.deviceId;
              final device = state.allDevices.firstWhere((d) => d.devId == deviceId);
              final cameraState = state.cameraStates[deviceId] ?? CameraStreamState.idle;

              return GestureDetector(
                onTap:
                    () => context.read<MultiCameraBloc>().add(ToggleFullscreenEvent(enable: true, cameraIndex: index)),
                child: _PreviewStripThumbnail(device: device, state: cameraState, displayName: viewItem.lensName),
              );
            },
          ),
        );
      },
    );
  }
}

class _PreviewStripThumbnail extends StatelessWidget {
  final TuyaCameraModel device;
  final CameraStreamState state;
  final String? displayName;

  const _PreviewStripThumbnail({required this.device, required this.state, this.displayName});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70.h,
      margin: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.white.withOpacity(0.3), width: 1),
        borderRadius: BorderRadius.circular(4.r),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(3.r),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (device.thumbnailPath != null && device.thumbnailPath!.isNotEmpty)
              Image.network(device.thumbnailPath!, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _buildPlaceholder())
            else
              _buildPlaceholder(),
            _buildOverlay(),
            if (state == CameraStreamState.streaming)
              Positioned(
                top: 4.h,
                right: 4.w,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                  child: Text('LIVE', style: TextStyle(color: Colors.white, fontSize: 8.sp)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: Colors.grey.shade800,
      child: Center(child: Icon(Icons.videocam, color: Colors.grey.shade600, size: 20.sp)),
    );
  }

  Widget _buildOverlay() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [Colors.black.withOpacity(0.8), Colors.transparent],
          ),
        ),
        child: Text(
          displayName ?? device.name,
          style: TextStyle(color: Colors.white, fontSize: 8.sp),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
