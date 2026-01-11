import 'package:camera_app/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class DeviceServiceWidget extends StatefulWidget {
  const DeviceServiceWidget({super.key});

  @override
  State<DeviceServiceWidget> createState() => _DeviceServiceWidgetState();
}

class _DeviceServiceWidgetState extends State<DeviceServiceWidget> {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(color: const Color(0xFF6C7CE7), borderRadius: BorderRadius.circular(12.r)),
      child: Row(
        children: [
          Container(
            width: 40.w,
            height: 40.h,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8.r)),
            child: Icon(Icons.security, color: const Color(0xFF6C7CE7), size: 24.sp),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "4SGen Protect",
                  style: TextStyle(color: Colors.white, fontSize: 16.sp, fontWeight: FontWeight.w600),
                ),
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                      decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(4.r)),
                      child: Text(
                        "Đã hết hạn",
                        style: TextStyle(color: Colors.white, fontSize: 10.sp, fontWeight: FontWeight.w500),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      "${S.of(context)!.expired} 1835 ${S.of(context)!.day}",
                      style: TextStyle(color: Colors.white70, fontSize: 12.sp),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            width: 32.w,
            height: 32.h,
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(16.r)),
            child: Icon(Icons.military_tech, color: Colors.white, size: 18.sp),
          ),
        ],
      ),
    );
  }
}
