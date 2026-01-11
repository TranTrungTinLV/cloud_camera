/// -------------------------------------------------------------------------
/// 📁 File: cloud_playback_controls.dart
/// ✅ Purpose: Cloud playback control overlay (pause, mute, speed)
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Playback control overlay widget (pause, mute, speed, fullscreen, record, snapshot)
class CloudPlaybackControls extends StatelessWidget {
  final bool isPaused;
  final bool isMuted;
  final bool isRecording;
  final int currentSpeed;
  final VoidCallback onPlayPause;
  final VoidCallback onMuteToggle;
  final VoidCallback onSpeedTap;
  final VoidCallback? onRecordTap;
  final VoidCallback? onSnapshotTap;
  final VoidCallback? onFullscreenTap;
  final bool isFullScreen;
  const CloudPlaybackControls({
    super.key,
    required this.isPaused,
    required this.isMuted,
    this.isRecording = false,
    required this.currentSpeed,
    required this.onPlayPause,
    required this.onMuteToggle,
    required this.onSpeedTap,
    this.onRecordTap,
    this.onSnapshotTap,
    this.onFullscreenTap,
    required this.isFullScreen,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 0.h,
      left: 0,
      right: 0,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.black12
        ),
        padding: EdgeInsets.symmetric(horizontal: 12.w),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Left Group: Play -> Mute -> Speed -> Record
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  spacing: 8.sp,
                  children: [
                    // Play/Pause button (Big Circle)
                    _buildCircleButton(
                      icon: isPaused ? Icons.play_arrow : Icons.pause,
                      onPressed: onPlayPause,
                      iconSize: isFullScreen ? 14.sp : 24.sp,
                    ),
                    // Mute/Unmute button (Icon only)
                    GestureDetector(
                      onTap: onMuteToggle,
                      child: Padding(
                        padding: EdgeInsets.all(4.w),
                        child: Icon(
                          isMuted ? Icons.volume_off : Icons.volume_up,
                          color: Colors.white,
                          size: isFullScreen ? 14.sp : 24.sp,
                        ),
                      ),
                    ),
                    // Speed button - match local playback style
                    GestureDetector(
                      onTap: onSpeedTap,
                      child: Text(
                        '${currentSpeed}x',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isFullScreen ? 11.sp : 14.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    // Record button
                    if (onRecordTap != null)
                      GestureDetector(
                        onTap: onRecordTap,
                        child: SizedBox(
                          width: 30.w,
                          height: 30.h,

                          child: isRecording ? Icon(Icons.stop, color: Colors.red, size: isFullScreen ? 14.sp : 24.sp) : Icon(Icons.videocam, color: Colors.white, size: isFullScreen ? 14.sp : 24.sp)

                        ),
                      ),

                    // Snapshot button (Imou style)
                    if (onSnapshotTap != null) ...[
                      GestureDetector(
                        onTap: onSnapshotTap,
                        child: Icon(Icons.camera_alt, color: Colors.white, size: isFullScreen ? 14.sp : 24.sp),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            // Right Group: Fullscreen
            if (onFullscreenTap != null)
              _buildCircleButton(
                icon: Icons.fullscreen,
                onPressed: onFullscreenTap!,
                iconSize: isFullScreen ? 14.sp : 24.sp,
                color: Colors.black.withOpacity(0.4),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCircleButton({required IconData icon, required VoidCallback onPressed, double? iconSize, Color? color}) {
    return GestureDetector(onTap: onPressed, child: Icon(icon, color: Colors.white, size: iconSize ?? 24.sp));
  }
}

/// Speed selector dialog
class SpeedSelectorDialog extends StatelessWidget {
  final int currentSpeed;
  final Function(int) onSpeedSelected;

  const SpeedSelectorDialog({super.key, required this.currentSpeed, required this.onSpeedSelected});

  static const List<int> _speeds = [1, 2, 4];

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      child: Container(
        padding: EdgeInsets.all(20.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Title
            Text(
              'Tốc độ phát',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, fontSize: 18.sp),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 20.h),

            // Speed options
            ..._speeds.map((speed) {
              final isSelected = speed == currentSpeed;
              return GestureDetector(
                onTap: () {
                  onSpeedSelected(speed);
                  Navigator.of(context).pop();
                },
                child: Container(
                  margin: EdgeInsets.only(bottom: 12.h),
                  padding: EdgeInsets.symmetric(vertical: 14.h),
                  decoration: BoxDecoration(
                    color: isSelected ? AppTheme.getPrimaryColor(context).withOpacity(0.1) : Colors.transparent,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: isSelected ? AppTheme.getPrimaryColor(context) : Colors.grey.withOpacity(0.3),
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${speed}x',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          color: isSelected ? AppTheme.getPrimaryColor(context) : null,
                        ),
                      ),
                      if (isSelected) ...[
                        SizedBox(width: 8.w),
                        Icon(Icons.check_circle, color: AppTheme.getPrimaryColor(context), size: 20.sp),
                      ],
                    ],
                  ),
                ),
              );
            }),

            SizedBox(height: 8.h),

            // Cancel button
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(S.of(context)!.close, style: TextStyle(fontSize: 14.sp)),
            ),
          ],
        ),
      ),
    );
  }
}
