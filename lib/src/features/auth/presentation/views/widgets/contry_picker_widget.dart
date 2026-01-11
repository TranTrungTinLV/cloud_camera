import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CountryPickerField extends StatelessWidget {
  final String selectedCountryName;
  final String selectedCountryCode;
  final VoidCallback onTap;

  const CountryPickerField({
    super.key,
    required this.selectedCountryName,
    required this.selectedCountryCode,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 20.w),
        height: 56.h,
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          border: Border.all(color: AppTheme.getTextColor(context)),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "$selectedCountryName +($selectedCountryCode)",
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppTheme.getTextColor(context), fontSize: 15.sp),
            ),
            Icon(Icons.arrow_drop_down, color: AppTheme.getIconColor(context), size: 24.sp),
          ],
        ),
      ),
    );
  }
}
