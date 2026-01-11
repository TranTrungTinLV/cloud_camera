import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class DeviceIllustration extends StatelessWidget {
  const DeviceIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 200.h,
      decoration: BoxDecoration(color: Colors.grey[50], borderRadius: BorderRadius.circular(12.r)),
      child: Stack(
        children: [
          // Main camera device
          Positioned(left: 80.w, top: 30.h, child: _buildCameraDevice()),

          // Cable illustration
          Positioned(
            left: 120.w,
            top: 110.h,
            child: Container(
              width: 60.w,
              height: 8.h,
              decoration: BoxDecoration(color: Colors.grey[400], borderRadius: BorderRadius.circular(4.r)),
            ),
          ),

          // Power adapter
          Positioned(
            right: 80.w,
            top: 100.h,
            child: Container(
              width: 40.w,
              height: 25.h,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6.r),
                border: Border.all(color: Colors.grey[300]!),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCameraDevice() {
    return Container(
      width: 100.w,
      height: 80.h,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 40.w,
            height: 40.h,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              shape: BoxShape.circle,
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: Icon(Icons.videocam_outlined, size: 20.r, color: Colors.grey),
          ),
          SizedBox(height: 8.h),
          Container(
            width: 20.w,
            height: 4.h,
            decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(2.r)),
          ),
        ],
      ),
    );
  }
}
