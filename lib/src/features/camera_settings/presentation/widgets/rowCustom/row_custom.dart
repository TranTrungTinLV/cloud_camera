import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class RowCustom extends StatelessWidget {
  const RowCustom({super.key, required this.icon, required this.name});
  final IconData icon;
  final String name;
  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 10.w,
      children: [
        Icon(icon, color: AppTheme.lightTextColor, size: 24.sp),
        Text(name, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 14.sp)),
      ],
    );
  }
}
