import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;
  final double? height;
  final double scale;

  const CustomSwitch({super.key, required this.value, required this.onChanged, this.scale = 0.8, this.height});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      height: height ?? 24.h,
      child: Transform.scale(
        alignment: Alignment.centerRight,
        scale: scale.sp,
        child: Switch(
          value: value,

          onChanged: onChanged,
          activeColor: isDarkMode ? AppTheme.lightSecondButtonColor : AppTheme.lightPrimaryColor,
          padding: EdgeInsets.all(0.sp),
        ),
      ),
    );
  }
}
