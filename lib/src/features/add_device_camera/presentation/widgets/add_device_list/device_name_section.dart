import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class DeviceIdSection extends StatelessWidget {
  final String deviceId;
  final VoidCallback onEditPressed;

  const DeviceIdSection({super.key, required this.deviceId, required this.onEditPressed});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        children: [
          Container(
            width: 80.w,
            height: 80.w,
            decoration: BoxDecoration(color: AppTheme.lightSecondButtonColor, shape: BoxShape.circle),
            child: Icon(Icons.location_on, size: 40.w, color: Colors.white),
          ),
          SizedBox(height: 20.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                deviceId,
                style: Theme.of(
                  context,
                ).textTheme.displayMedium?.copyWith(fontSize: 18.sp, fontWeight: FontWeight.w600),
              ),
              SizedBox(width: 8.w),
              GestureDetector(
                onTap: onEditPressed,
                child: Container(
                  padding: EdgeInsets.all(4.w),
                  decoration: BoxDecoration(
                    color: AppTheme.lightSecondButtonColor,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                  child: Icon(Icons.edit, size: 16.w, color: Colors.white),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
