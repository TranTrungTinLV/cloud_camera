import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class FamilySelectionCard extends StatelessWidget {
  final String selectedFamily;
  final VoidCallback onTap;

  const FamilySelectionCard({super.key, required this.selectedFamily, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: AppTheme.lightSecondButtonColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: AppTheme.lightSecondButtonColor.withOpacity(0.3), width: 1),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                selectedFamily,
                style: TextStyle(fontSize: 14.sp, color: AppTheme.lightSecondButtonColor, fontWeight: FontWeight.w500),
              ),
            ),
            Container(
              padding: EdgeInsets.all(4.w),
              decoration: BoxDecoration(
                color: AppTheme.lightSecondButtonColor,
                borderRadius: BorderRadius.circular(4.r),
              ),
              child: Icon(Icons.check, size: 16.w, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}
