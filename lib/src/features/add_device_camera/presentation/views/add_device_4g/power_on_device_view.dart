import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/enums/customButtonType.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/add_device_camera/presentation/views/add_device_4g/build_indicator_widget.dart';
import 'package:camera_app/src/features/add_device_camera/presentation/views/add_device_4g/network_setup_view.dart';
import 'package:camera_app/src/widgets/appBar/custom_appbar_widget.dart';
import 'package:camera_app/src/widgets/bottom/customBottom.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// -------------------------------------------------------------------------
/// 📁 Màn hình: PowerOnDeviceView (CẬP NHẬT)
///
/// ✅ Mục đích:
/// Hướng dẫn người dùng bật nguồn thiết bị camera 4G và chuẩn bị token
///
/// ✅ Luồng hoạt động:
/// 1. Hiển thị hướng dẫn bật nguồn thiết bị
/// 2. Khi bấm "Tiếp theo": Lấy homeId và token
/// 3. Sau khi có token: Chuyển sang NetworkSetupView với token
///
/// ✅ Chức năng chính:
/// 1. Hiển thị hình ảnh minh họa cách bật nguồn thiết bị
/// 2. Hướng dẫn chi tiết về các cổng và nút bấm
/// 3. Chỉ ra trạng thái đèn báo hiệu cần đạt được
/// 4. Tự động lấy homeId và token trước khi chuyển màn hình
///
/// ⚠️ Lưu ý:
/// - Màn hình này chuẩn bị token cho NetworkSetupView
/// - Cần đảm bảo có homeId và token trước khi chuyển màn hình
/// -------------------------------------------------------------------------
class PowerOnDeviceView extends StatefulWidget {
  const PowerOnDeviceView({super.key});

  @override
  State<PowerOnDeviceView> createState() => _PowerOnDeviceViewState();
}

class _PowerOnDeviceViewState extends State<PowerOnDeviceView> {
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

                    // Device Image
                    _buildDeviceImage(),

                    SizedBox(height: 20.h),

                    // Pagination Indicator
                    BuildPageIndicatorWidget(currentIndex: 1),

                    SizedBox(height: 20.h),

                    // Instructions
                    _buildInstructions(),

                    const Spacer(),

                    // Action Buttons
                    _buildActionButtons(context, localizations),

                    SizedBox(height: 30.h),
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

  Widget _buildDeviceImage() {
    return Container(
      width: double.infinity,
      height: 300.h,
      decoration: BoxDecoration(color: AppTheme.getSurfaceColor(context), borderRadius: BorderRadius.circular(20.r)),
      child: Stack(
        children: [
          // Device Image Placeholder
          Center(
            child: Container(
              width: 200.w,
              height: 200.w,
              decoration: BoxDecoration(color: Colors.grey.withOpacity(0.2), borderRadius: BorderRadius.circular(15.r)),
              child: Icon(Icons.camera_alt, size: 80.sp, color: Colors.grey),
            ),
          ),

          // Finger Pressing Button
          Positioned(
            bottom: 80.h,
            right: 100.w,
            child: Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(color: Colors.orange.withOpacity(0.8), shape: BoxShape.circle),
              child: Icon(Icons.touch_app, color: Colors.white, size: 24.sp),
            ),
          ),

          // Ports Section
          Positioned(
            bottom: 40.h,
            left: 50.w,
            child: Column(
              children: [
                // Micro USB Port
                Container(
                  width: 60.w,
                  height: 20.h,
                  decoration: BoxDecoration(color: Colors.grey, borderRadius: BorderRadius.circular(5.r)),
                  child: Center(
                    child: Text(
                      'USB',
                      style: TextStyle(color: Colors.white, fontSize: 10.sp, fontWeight: FontWeight.w500),
                    ),
                  ),
                ),

                SizedBox(height: 10.h),

                // SIM Port
                Container(
                  width: 60.w,
                  height: 20.h,
                  decoration: BoxDecoration(color: Colors.blue, borderRadius: BorderRadius.circular(5.r)),
                  child: Center(
                    child: Text(
                      'SIM',
                      style: TextStyle(color: Colors.white, fontSize: 10.sp, fontWeight: FontWeight.w500),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Status Indicators
          Positioned(
            bottom: 40.h,
            right: 50.w,
            child: Row(
              children: [
                _buildStatusIndicator(1, false),
                SizedBox(width: 8.w),
                _buildStatusIndicator(2, true),
                SizedBox(width: 8.w),
                _buildStatusIndicator(3, false),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusIndicator(int number, bool isActive) {
    return Container(
      width: 20.w,
      height: 20.w,
      decoration: BoxDecoration(
        color: isActive ? Colors.grey : Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.grey, width: 2),
      ),
      child: Center(
        child: Text(
          '$number',
          style: TextStyle(color: isActive ? Colors.white : Colors.grey, fontSize: 10.sp, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildInstructions() {
    final localizations = S.of(context);
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), borderRadius: BorderRadius.circular(15.r)),
      child: Text(
        localizations?.power_on_device ?? "",
        textAlign: TextAlign.center,
        style: TextStyle(color: AppTheme.getTextColor(context), fontSize: 16.sp, fontWeight: FontWeight.w500),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, S localizations) {
    return Column(
      children: [
        // Next Button
        CustomBottom(
          title: localizations.cont,
          onPressed: () {
            // Chuyển sang màn hình tiếp theo
            Navigator.push(context, MaterialPageRoute(builder: (context) => const NetworkSetupView()));
          },
          type: CustomButtonType.gradient,
          width: double.infinity,
          horizontal: 20.w,
          vertical: 10.h,
        ),
      ],
    );
  }
}
