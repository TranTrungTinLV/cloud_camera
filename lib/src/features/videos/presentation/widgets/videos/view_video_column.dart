import 'dart:io';

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/widgets/customIcon/custom_icons_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// ignore: must_be_immutable
class ViewVideoColsItem extends StatelessWidget {
  ViewVideoColsItem({super.key, this.isShow = false, this.isOnline = false, this.title});
  bool? isOnline;
  bool isShow;
  String? title;
  @override
  Widget build(BuildContext context) {
    final localization = S.of(context);
    return Stack(
      children: [
        Stack(
          children: [
            Container(
              width: double.infinity,
              height: 252.h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10.r),
                image: DecorationImage(fit: BoxFit.cover, image: AssetImage('assets/images/video.png')),
              ),
            ),
            Positioned(
              top: 12.h,
              left: 12.w,
              child: Container(
                height: 30.h,
                width: 120.w,
                padding: EdgeInsets.symmetric(vertical: 5.h),
                decoration: BoxDecoration(
                  color: AppTheme.lightBackgroundColor,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 8.sp,
                  children: [
                    Container(
                      width: 12.w,
                      height: 12.h,
                      decoration: BoxDecoration(color: isOnline! ? Colors.green : Colors.red, shape: BoxShape.circle),
                    ),
                    Text(title ?? '', style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 12.sp)),
                  ],
                ),
              ),
            ),
          ],
        ),
        // Thanh controls ở Màn hình Home
        if (!isShow)
          Positioned(
            right: 0,
            left: 0,
            bottom: 0,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 27.w, vertical: 10.w),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.only(bottomLeft: Radius.circular(10.r), bottomRight: Radius.circular(10.r)),
                color: AppTheme.lightTextColor.withOpacity(0.5),
              ),

              width: double.infinity,
              height: Platform.isAndroid ? 70.h : 80.h,

              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  columnIcons(
                    icon: Icons.restore,
                    title: localization?.tab_playback ?? "Xem lại",
                    textColor: AppTheme.lightSurfaceColor,
                  ),
                  columnIcons(
                    icon: Icons.mic,
                    title: localization?.use_microphone ?? "Đàm thoại",
                    textColor: AppTheme.lightSurfaceColor,
                  ),
                  columnIcons(
                    icon: Icons.notifications_none,
                    title: localization?.tab_warning ?? "Cảnh báo",
                    textColor: AppTheme.lightSurfaceColor,
                  ),
                  columnIcons(
                    icon: Icons.settings,
                    title: localization?.settings ?? "Cài đặt",
                    textColor: AppTheme.lightSurfaceColor,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
