import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class FullscreenBtnWidget extends StatelessWidget {
  final void Function(BuildContext context) toggleFullScreen;

  const FullscreenBtnWidget({super.key, required this.toggleFullScreen});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => toggleFullScreen(context),
      child: Container(
        padding: EdgeInsets.all(8.r),
        decoration: BoxDecoration(color: AppTheme.darkOpacity, shape: BoxShape.circle),
        child: Icon(Icons.fullscreen, color: Colors.white, size: 24.sp),
      ),
    );
  }
}
