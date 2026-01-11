// screens/device_setup_screen.dart

library;

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/enums/customButtonType.dart';
import 'package:camera_app/src/features/add_device_camera/presentation/widgets/widgets.dart';
import 'package:camera_app/src/widgets/appBar/custom_appbar_widget.dart';
import 'package:camera_app/src/widgets/bottom/customBottom.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// -------------------------------------------------------------------------
/// 📁 Màn hình: DeviceSetupScreen
///
/// ✅ Mục đích:
/// Hướng dẫn người dùng thiết lập lại thiết bị vật lý trước khi cài đặt phần mềm.
///
/// ✅ Chức năng chính:
/// 1. Hiển thị minh họa trực quan về thiết bị camera
/// 2. Hướng dẫn các bước thao tác vật lý với thiết bị
/// 3. Giải thích trạng thái đèn báo hiệu cần đạt được
/// 4. Cho phép chuyển sang bước cài đặt WiFi tiếp theo
///
/// ⚠️ Lưu ý:
/// - Màn hình này chỉ tập trung vào hướng dẫn thao tác vật lý với thiết bị
/// - Cần đảm bảo hình ảnh minh họa rõ ràng, dễ hiểu
/// -------------------------------------------------------------------------
class DeviceSetupScreen extends StatelessWidget {
  const DeviceSetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);

    return Scaffold(
      appBar: CustomAppBar(onBackPressed: () => Navigator.pop(context), title: localizations?.device_setup ?? ""),
      body: Padding(
        padding: EdgeInsets.all(10.r),
        child: Column(
          children: [
            SizedBox(height: 10.h),
            // Device illustration
            const DeviceIllustration(),
            // Setup instructions
            SetupInstructions(localizations: localizations),
            // Continue button
            CustomBottom(
              title: localizations?.cont ?? "Tiếp tục",
              onPressed: () => Navigator.pushNamed(context, '/wifi-setup'),
              type: CustomButtonType.gradient,
            ),
          ],
        ),
      ),
    );
  }
}
