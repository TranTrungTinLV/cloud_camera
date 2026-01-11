/// -------------------------------------------------------------------------
/// 📁 File: multi_camera_controls.dart
///
/// ✅ Mục đích: Bottom controls cho màn hình multi-camera
/// ✅ Controls: Chụp hình, Record, PTZ, Độ phân giải
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/video_controls/video_controls_bloc.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/video_controls/video_controls_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

enum MultiCameraAction { screenshot, record, ptz, resolution, talk, voice, fullscreen }

class MultiCameraControlsWidget extends StatelessWidget {
  final bool isPtzActive;
  final bool isLandscape;
  final bool hasPtzSupport;
  final ValueChanged<MultiCameraAction> onAction;

  const MultiCameraControlsWidget({
    super.key,
    this.isPtzActive = false,
    this.isLandscape = false,
    this.hasPtzSupport = true,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<VideoControlsBloc, VideoControlsState>(
      builder: (context, state) {
        return isLandscape ? _buildLandscapeControls(context, state) : _buildPortraitControls(context, state);
      },
    );
  }

  Widget _buildPortraitControls(BuildContext context, VideoControlsState state) {
    final l10n = S.of(context);
    return Container(
      padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 8.w),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, -2))],
      ),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildControlItem(
              icon: Icons.camera_alt_outlined,
              label: l10n?.capture ?? 'Chụp',
              onTap: () => onAction(MultiCameraAction.screenshot),
            ),
            _buildControlItem(
              icon: state.isRecording ? Icons.stop_circle : Icons.videocam,
              label: state.isRecording ? (l10n?.stopped ?? 'Dừng') : (l10n?.record ?? 'Ghi'),
              isActive: state.isRecording,
              activeColor: Colors.red,
              onTap: () => onAction(MultiCameraAction.record),
            ),
             _buildControlItem(
              icon: Icons.fullscreen,
              label: 'Toàn màn hình', // TODO: Add l10n
              onTap: () => onAction(MultiCameraAction.fullscreen),
            ),
            _buildControlItem(
              icon: state.isTalkEnabled ? Icons.mic : Icons.mic_none,
              label: l10n?.talk ?? 'Nói',
              isActive: state.isTalkEnabled,
              activeColor: AppTheme.lightPrimaryColor,
              onTap: () => onAction(MultiCameraAction.talk),
            ),
            if (hasPtzSupport)
              _buildControlItem(
                icon: Icons.control_camera,
                label: 'PTZ',
                isActive: isPtzActive,
                activeColor: AppTheme.lightPrimaryColor,
                onTap: () => onAction(MultiCameraAction.ptz),
              ),
            _buildControlItem(
              icon: state.isVoiceEnabled ? Icons.volume_up : Icons.volume_off,
              label: l10n?.listen_audio ?? 'Nghe',
              isActive: !state.isVoiceEnabled,
              onTap: () => onAction(MultiCameraAction.voice),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLandscapeControls(BuildContext context, VideoControlsState state) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 12.w),
      decoration: BoxDecoration(color: Colors.black.withOpacity(0.7), borderRadius: BorderRadius.circular(30.r)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildLandscapeIcon(icon: Icons.camera_alt_outlined, onTap: () => onAction(MultiCameraAction.screenshot)),
          SizedBox(width: 16.w),
          _buildLandscapeIcon(
            icon: state.isRecording ? Icons.stop : Icons.videocam,
            isActive: state.isRecording,
            activeColor: Colors.red,
            onTap: () => onAction(MultiCameraAction.record),
          ),
          SizedBox(width: 16.w),
          _buildLandscapeIcon(
            icon: state.isTalkEnabled ? Icons.mic : Icons.mic_none,
            isActive: state.isTalkEnabled,
            activeColor: AppTheme.lightPrimaryColor,
            onTap: () => onAction(MultiCameraAction.talk),
          ),
          if (hasPtzSupport) ...[
            SizedBox(width: 16.w),
            _buildLandscapeIcon(
              icon: Icons.control_camera,
              isActive: isPtzActive,
              activeColor: AppTheme.lightPrimaryColor,
              onTap: () => onAction(MultiCameraAction.ptz),
            ),
          ],
          SizedBox(width: 16.w),
          _buildLandscapeIcon(
            icon: state.isVoiceEnabled ? Icons.volume_up : Icons.volume_off,
            isActive: !state.isVoiceEnabled,
            onTap: () => onAction(MultiCameraAction.voice),
          ),
        ],
      ),
    );
  }

  Widget _buildControlItem({
    required IconData icon,
    required String label,
    bool isActive = false,
    Color? activeColor,
    required VoidCallback onTap,
  }) {
    return Builder(
      builder: (context) {
        final color = isActive ? (activeColor ?? AppTheme.lightPrimaryColor) : Colors.grey.shade700;
        return InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8.r),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 24.sp, color: color),
                SizedBox(height: 4.h),
                Text(
                  label,
                  style: TextStyle(fontSize: 11.sp, color: color),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLandscapeIcon({
    required IconData icon,
    bool isActive = false,
    Color? activeColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20.r),
      child: Padding(
        padding: EdgeInsets.all(4.w),
        child: Icon(icon, size: 22.sp, color: isActive ? (activeColor ?? AppTheme.lightPrimaryColor) : Colors.white),
      ),
    );
  }
}
