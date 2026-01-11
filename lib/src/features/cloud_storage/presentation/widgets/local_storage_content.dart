import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/widgets/bottom/customBottom.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Nội dung tab Local Storage
class LocalStorageContent extends StatelessWidget {
  const LocalStorageContent({super.key, required this.onAddPressed});

  final VoidCallback onAddPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        children: [
          const Spacer(),
          _buildNoSDCardCard(context),
          const Spacer(),
          CustomBottom(onPressed: onAddPressed, title: l10n?.add_button ?? 'Add', width: 360.w),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildNoSDCardCard(BuildContext context) {
    final l10n = S.of(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 40.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.getPrimaryColor(context), const Color(0xFFD9A08D)],
        ),
        borderRadius: BorderRadius.circular(20.sp),
      ),
      child: Column(
        children: [
          // SD Card icon
          _buildSDCardIcon(),
          SizedBox(height: 24.h),

          // Title
          Text(
            l10n?.local_storage_title ?? 'No SD Card Installed',
            style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: AppTheme.getTextColor(context)),
          ),
          SizedBox(height: 12.h),

          // Description
          Text(
            l10n?.local_storage_description ??
                'For video storage options, you can subscribe to the 4SGen Protect package to use cloud storage service, or alternatively, you can insert an SD card into the camera to store your recordings.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14.sp, color: AppTheme.getTextColor(context).withOpacity(0.7), height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _buildSDCardIcon() {
    return Container(
      width: 100,
      height: 120,
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Notch at top
            Container(
              width: 60,
              height: 8,
              decoration: BoxDecoration(color: const Color(0xFFE8B4A0), borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(height: 4),
            // Contact pins
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                3,
                (index) => Container(
                  width: 12,
                  height: 16,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(color: const Color(0xFFE8B4A0), borderRadius: BorderRadius.circular(2)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
