import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CameraName extends StatelessWidget {
  final String cameraName;
  final bool isOnline;
  const CameraName({super.key, required this.cameraName, required this.isOnline});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50.h,
      width: 150.w,
      padding: EdgeInsets.symmetric(horizontal: 8.w),
      decoration: BoxDecoration(color: Colors.black.withOpacity(0.5), borderRadius: BorderRadius.circular(10.r)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 10.w,
            height: 10.h,
            decoration: BoxDecoration(color: isOnline ? Colors.green : Colors.red, shape: BoxShape.circle),
          ),
          SizedBox(width: 5.w),
          Text(cameraName, style: TextStyle(color: Colors.white, fontSize: 11.sp)),
        ],
      ),
    );
  }
}
