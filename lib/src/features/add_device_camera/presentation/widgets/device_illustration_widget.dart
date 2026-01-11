/// -------------------------------------------------------------------------
/// 📁 device_illustration_widget.dart
///
/// ✅ Mục đích:
/// Widget hiển thị hình ảnh minh họa thiết bị camera với device ID
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class DeviceIllustrationWidget extends StatelessWidget {
  final String deviceId;

  const DeviceIllustrationWidget({super.key, required this.deviceId});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 160.w,
        height: 160.h,
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [],
          border: Border.all(color: AppTheme.lightTextSecondaryColor),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.videocam_outlined, size: 40.r, color: AppTheme.lightTextSecondaryColor),
            SizedBox(height: 8.h),
            Text(
              deviceId,
              style: TextStyle(fontSize: 10.sp, color: AppTheme.lightTextSecondaryColor, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}
