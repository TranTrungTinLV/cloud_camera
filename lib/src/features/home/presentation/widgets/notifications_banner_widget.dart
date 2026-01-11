import 'package:camera_app/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class NotificationBannerWidget extends StatelessWidget {
  final S? localization;

  const NotificationBannerWidget({super.key, this.localization});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: Color(0xFFFFF3E0),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: Color(0xFFFFE0B2)),
      ),
      child: Row(
        children: [
          Icon(Icons.notifications, color: Color(0xFFFF9800), size: 20.sp),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              localization?.click_to_show_noti ?? "Nhấn vào đây để thiết kế thị cảnh thông minh ...",
              style: TextStyle(fontSize: 14.sp, color: Color(0xFFE65100)),
            ),
          ),
          Icon(Icons.arrow_forward_ios, color: Color(0xFFFF9800), size: 16.sp),
        ],
      ),
    );
  }
}
