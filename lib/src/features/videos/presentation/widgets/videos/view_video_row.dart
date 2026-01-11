import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ViewVideoRowItem extends StatelessWidget {
  final bool isOnline;
  const ViewVideoRowItem({super.key, required this.isOnline});

  @override
  Widget build(BuildContext context) {
    final localization = S.of(context);
    return SizedBox(
      width: 171.w,
      height: 300.h,
      child: Card(
        clipBehavior: Clip.hardEdge,
        elevation: 2,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.w),
          child: Column(
            spacing: 8.h,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Container(
                      width: double.infinity,
                      height: 252.h,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10.r),
                        color: isOnline ? Colors.green : Colors.red,
                        image: DecorationImage(fit: BoxFit.cover, image: AssetImage('assets/images/video.png')),
                      ),
                    ),
                    Positioned(
                      top: 8.h,
                      right: 8.w,
                      child: Container(
                        width: 12.w,
                        height: 12.h,
                        decoration: BoxDecoration(color: isOnline ? Colors.green : Colors.red, shape: BoxShape.circle),
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                localization?.room_guest ?? "Phòng khách",
                style: Theme.of(context).textTheme.displayMedium?.copyWith(fontSize: 14.sp),
              ),
              Text(
                "5 ${localization?.minutes_ago ?? "phút trước"}",
                style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 12.sp),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    spacing: 4.w,
                    children: [
                      Icon(Icons.remove_red_eye_outlined, color: AppTheme.lightSecondaryColor),
                      Text(
                        localization?.live_view ?? "Xem trực tiếp",
                        style: Theme.of(
                          context,
                        ).textTheme.bodySmall?.copyWith(fontSize: 12.sp, color: AppTheme.lightSecondaryColor),
                      ),
                    ],
                  ),
                  Icon(Icons.settings, color: AppTheme.lightTextSecondaryColor, size: 16.sp),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
