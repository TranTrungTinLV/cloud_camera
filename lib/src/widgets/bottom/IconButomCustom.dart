import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class IconButomCustom extends StatelessWidget {
  const IconButomCustom({super.key, required this.icon, required this.onTap, this.size});
  final IconData icon;
  final VoidCallback onTap;
  final double? size;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Icon(size: size ?? 26.sp, icon, color: AppTheme.lightTextSecondaryColor),
    );
  }
}
