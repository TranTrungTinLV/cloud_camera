/// -------------------------------------------------------------------------
/// 📁 File: multi_ptz_overlay.dart
///
/// ✅ PTZ Overlay cho màn hình multi-tracking
/// - Hiển thị joystick PTZ trên camera item được chọn
/// - Background overlay semi-transparent
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/src/features/videos/presentation/widgets/controls/ptz/ptz_joystick_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class MultiPtzOverlay extends StatelessWidget {
  final VoidCallback onClose;
  final VoidCallback? onUserInteraction;

  const MultiPtzOverlay({
    super.key,
    required this.onClose,
    this.onUserInteraction,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Background overlay
        Positioned.fill(
          child: GestureDetector(
            onTap: onClose,
            child: Container(color: Colors.black.withOpacity(0.5)),
          ),
        ),
        // PTZ Joystick ở bottom
        Positioned(
          left: 0,
          right: 0,
          bottom: 100.h,
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 20.w),
            padding: EdgeInsets.all(20.w),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(20.r),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, -3)),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Close button
                Align(
                  alignment: Alignment.topRight,
                  child: GestureDetector(
                    onTap: onClose,
                    child: Container(
                      width: 32.w,
                      height: 32.h,
                      decoration: BoxDecoration(color: Colors.grey[200], shape: BoxShape.circle),
                      child: Icon(Icons.close, size: 18.sp, color: Colors.grey[600]),
                    ),
                  ),
                ),
                SizedBox(height: 10.h),
                // PTZ Joystick
                PtzJoystickWidget(
                  size: 180.w,
                  knobRadius: 22.r,
                  showZoomControls: false,
                  backgroundColor: Colors.grey[100],
                  backgroundOpacity: 1.0,
                  borderRadius: 90.r,
                  isFullScreen: false,
                  onUserInteraction: onUserInteraction,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
