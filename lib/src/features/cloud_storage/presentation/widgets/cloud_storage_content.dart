import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/widgets/bottom/customBottom.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Nội dung tab Cloud Storage
class CloudStorageContent extends StatelessWidget {
  const CloudStorageContent({super.key, required this.onAddPressed});

  final VoidCallback onAddPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    return Padding(
      padding: EdgeInsets.all(10.0.w),
      child: Column(
        children: [
          const Spacer(),
          _build4SGenCloudCard(context),
          const Spacer(),
          CustomBottom(onPressed: onAddPressed, title: l10n?.add_button ?? 'Add', width: 360.w),
          SizedBox(height: 20.h),
        ],
      ),
    );
  }

  Widget _build4SGenCloudCard(BuildContext context) {
    final l10n = S.of(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.getPrimaryColor(context), const Color(0xFFD9A08D)],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          SizedBox(
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n?.cloud_storage_title ?? '4SGen Cloud Storage',
                  style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: AppTheme.getTextColor(context)),
                ),
                SizedBox(height: 4.h),
                Text(
                  l10n?.cloud_storage_subtitle ?? 'Upgrade to smarter video cloud!',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: AppTheme.getTextColor(context).withOpacity(0.9),
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16.h),

          // Storage Plans
          Row(
            children: [
              _buildStoragePlanChip(l10n?.cloud_storage_plan_7days ?? '7 days', context),
              SizedBox(width: 8.w),
              _buildStoragePlanChip(l10n?.cloud_storage_plan_30days ?? '30 days', context),
            ],
          ),
          SizedBox(height: 16.h),

          // Feature list
          _buildFeatureItem(
            Icons.notifications_active_outlined,
            l10n?.cloud_storage_feature_1 ?? 'Get notifications you care about',
            context,
          ),
          SizedBox(height: 12.h),
          _buildFeatureItem(Icons.search, l10n?.cloud_storage_feature_2 ?? 'Smart search during playback', context),
          SizedBox(height: 12.h),
          _buildFeatureItem(
            Icons.auto_awesome_outlined,
            l10n?.cloud_storage_feature_3 ?? 'Custom alerts with vivid descriptions',
            context,
          ),
        ],
      ),
    );
  }

  Widget _buildStoragePlanChip(String text, BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4, offset: const Offset(0, 2))],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.cloud_outlined, size: 14.sp, color: AppTheme.getPrimaryColor(context)),
          SizedBox(width: 4.w),
          Text(
            text,
            style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w600, color: AppTheme.getPrimaryColor(context)),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String text, BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 32.w,
          height: 32.h,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4, offset: const Offset(0, 1))],
          ),
          child: Icon(icon, size: 16.sp, color: AppTheme.getPrimaryColor(context)),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: Text(
            text,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12.sp, color: Colors.black87, height: 1.3),
          ),
        ),
      ],
    );
  }
}
