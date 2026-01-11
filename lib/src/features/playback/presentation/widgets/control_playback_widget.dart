import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconify_flutter/iconify_flutter.dart';

/// Widget tối ưu cho control playback với const constructors
class ControlPlaybackWidget extends StatelessWidget {
  const ControlPlaybackWidget({
    super.key,
    required this.icons,
    required this.colorIcon,
    required this.speed,
    required this.colorSpeed,
  });

  final Object? icons;
  final Color colorIcon;
  final String speed;
  final Color colorSpeed;

  @override
  Widget build(BuildContext context) {
    return Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(5.r),
          color: AppTheme.lightTextSecondaryColor.withOpacity(0.1),
        ),
        alignment: Alignment.center,
        width: 50.w,
        height: 50.h,
        child:  (icons != null) ? _buildIcon(icons!) : Text(speed, style: TextStyle(color: colorSpeed, fontSize: 14.sp)),
    );
  }

  Widget _buildIcon(Object icon) {
    if (icon is IconData) {
      return Icon(icon, size: 24.sp, color: colorIcon);
    } else if (icon is String) {
      return Iconify(icon, size: 24.sp, color: colorIcon);
    } else {
      debugPrint('🔍 icon type = ${icons.runtimeType}');
      throw ArgumentError('icons must be either IconData or String');
    }
  }
}
