import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/widgets/bottom/customBottom.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

/// Widget for displaying cloud storage purchase prompt
class CloudPurchasePrompt extends StatelessWidget {
  final VoidCallback onPurchasePressed;

  const CloudPurchasePrompt({super.key, required this.onPurchasePressed});

  @override
  Widget build(BuildContext context) {
    final localization = S.of(context)!;
    final content = [
      localization.cloud_storage_7_days,
      localization.download_sd_recordings,
      localization.security_report,
      localization.share_device_10_users,
      localization.device_health_protection,
    ];

    return Container(
      padding: EdgeInsetsDirectional.symmetric(horizontal: 30.w),
      margin: EdgeInsets.symmetric(horizontal: 25.w, vertical: 30.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10.r),
        image: DecorationImage(
          image:
              Theme.of(context).brightness == Brightness.dark
                  ? const AssetImage('assets/images/cloudVideo_dark.png')
                  : const AssetImage('assets/images/cloudVideo.png'),
          fit: BoxFit.contain,
        ),
      ),
      child: Stack(
        children: [
          // Text inside image
          Positioned(
            top: 100.h,
            left: 4.w,
            right: 16.w,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  localization.cloud_storage_subtitle,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold, fontSize: 18.sp),
                ),
                SizedBox(height: 10.h),
                Text(
                  localization.cloud_storage_feature_1,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 14.sp),
                ),
              ],
            ),
          ),

          // Features list
          Column(
            spacing: 20.h,
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              content.length,
              (index) => Row(
                children: [
                  SvgPicture.asset('assets/images/icons/check_circle.svg'),
                  SizedBox(width: 8.w),
                  Flexible(
                    child: Text(
                      content[index],
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 14.sp),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Purchase button
          Positioned(
            bottom: 16.h,
            left: 0,
            right: 0,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: CustomBottom(
                onPressed: onPurchasePressed,
                title: localization.add_button,
                vertical: 50.h,
                horizontal: 50.w,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
