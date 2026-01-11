import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/enums/customButtonType.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/add_device_camera/presentation/views/add_device_4g/build_indicator_widget.dart';
import 'package:camera_app/src/widgets/appBar/custom_appbar_widget.dart';
import 'package:camera_app/src/widgets/bottom/customBottom.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'power_on_device_view.dart';

/// -------------------------------------------------------------------------
/// 📁 Màn hình: SimCardInstallationView
///
/// ✅ Mục đích:
/// Hướng dẫn người dùng cài đặt SIM card vào thiết bị camera 4G
///
/// ✅ Chức năng chính:
/// 1. Hiển thị 3 bước cài đặt SIM card với hình ảnh minh họa
/// 2. Hướng dẫn chi tiết từng bước thao tác
/// 3. Xác nhận SIM card đã được cài đặt đúng cách
/// 4. Chuyển sang bước tiếp theo
///
/// ⚠️ Lưu ý:
/// - Màn hình này tập trung vào hướng dẫn cài đặt SIM card
/// - Cần đảm bảo hình ảnh minh họa rõ ràng, dễ hiểu
/// -------------------------------------------------------------------------
class SimCardInstallationView extends StatelessWidget {
  const SimCardInstallationView({super.key});
  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context)!;
    return Scaffold(
      backgroundColor: AppTheme.getBackgroundColor(context),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(context, localizations),

            // Main Content
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  children: [
                    SizedBox(height: 30.h),
                    // Installation Steps
                    _buildInstallationSteps(context, localizations),

                    SizedBox(height: 20.h),

                    // Pagination Indicator
                    BuildPageIndicatorWidget(currentIndex: 0),

                    SizedBox(height: 20.h),

                    // Instructions
                    _buildInstructions(context, localizations),

                    const Spacer(),

                    // Next Button
                    _buildNextButton(context),

                    // SizedBox(height: 30.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, S localizations) {
    return CustomAppBar(title: localizations.add_device_title, onBackPressed: () => Navigator.pop(context));
  }

  Widget _buildInstallationSteps(BuildContext context, S localizations) {
    return Column(
      children: [
        // Row 1: Step 1 and 2
        Row(
          children: [
            Expanded(
              child: _buildStepCard(
                context,
                stepNumber: 1,
                imagePath: 'assets/images/sim_step1.png', // Cần thêm ảnh này
                description: localizations.installer_sim_1,
                isActive: true,
              ),
            ),
            SizedBox(width: 15.w),
            Expanded(
              child: _buildStepCard(
                context,
                stepNumber: 2,
                imagePath: 'assets/images/sim_step2.png', // Cần thêm ảnh này
                description: localizations.installer_sim_2,
                isActive: false,
              ),
            ),
          ],
        ),

        SizedBox(height: 15.h),

        // Row 2: Step 3
        Center(
          child: SizedBox(
            width: 0.5.sw,
            child: _buildStepCard(
              context,
              stepNumber: 3,
              imagePath: 'assets/images/sim_step3.png', // Cần thêm ảnh này
              description: localizations.installer_sim_3,
              isActive: false,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStepCard(
    BuildContext context, {
    required int stepNumber,
    required String imagePath,
    required String description,
    required bool isActive,
  }) {
    return Container(
      padding: EdgeInsets.all(15.w),
      decoration: BoxDecoration(
        color: AppTheme.getSurfaceColor(context),
        borderRadius: BorderRadius.circular(15.r),
        boxShadow: [
          BoxShadow(
            color:
                Theme.of(context).brightness == Brightness.dark
                    ? Colors.white.withOpacity(0.1)
                    : Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          // Step Number
          Container(
            width: 30.w,
            height: 30.w,
            decoration: BoxDecoration(
              color: isActive ? AppTheme.lightPrimaryColor : Colors.grey.withOpacity(0.3),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$stepNumber',
                style: TextStyle(
                  color: isActive ? Colors.white : Colors.grey,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          SizedBox(height: 15.h),

          // Image Placeholder (thay thế bằng ảnh thực tế)
          Container(
            width: 80.w,
            height: 80.w,
            decoration: BoxDecoration(
              color:
                  Theme.of(context).brightness == Brightness.dark
                      ? Colors.white.withOpacity(0.2)
                      : Colors.grey.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(Icons.sim_card, size: 40.sp, color: AppTheme.getIconColor(context)),
          ),

          SizedBox(height: 10.h),

          // Description
          Text(
            description,
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.getTextColor(context), fontSize: 12.sp, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildInstructions(BuildContext context, S localizations) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: AppTheme.getSecondaryBackgroundColor(context).withOpacity(0.1),
        borderRadius: BorderRadius.circular(15.r),
      ),
      child: Text(
        localizations.confirm_install_sim,
        textAlign: TextAlign.center,
        style: TextStyle(color: AppTheme.getTextColor(context), fontSize: 14.sp, height: 1.5),
      ),
    );
  }

  Widget _buildNextButton(BuildContext context) {
    final localizations = S.of(context);
    return CustomBottom(
      title: localizations?.cont ?? "",
      onPressed: () {
        // Chuyển sang màn hình tiếp theo
        Navigator.push(context, MaterialPageRoute(builder: (context) => const PowerOnDeviceView()));
      },
      type: CustomButtonType.gradient,
      width: double.infinity,
      horizontal: 20.w,
      vertical: 30.h,
    );
  }
}
