/// -------------------------------------------------------------------------
/// 📁 firmware_upgrade_scr.dart
///
/// ✅ Mục đích:
/// Màn hình nâng cấp firmware cho thiết bị.
///
/// ✅ Flow:
/// - Khi vào màn hình sẽ hiển thị toast thông báo phiên bản mới nhất.
/// - Hiển thị thông tin phiên bản hiện tại.
/// - Nút xác nhận để thoát về màn trước.
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/widgets/bottom/customBottom.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// 👉 Màn hình cập nhật firmware cho thiết bị camera.
class FirmwareUpgradeScreen extends StatefulWidget {
  const FirmwareUpgradeScreen({super.key});

  @override
  State<FirmwareUpgradeScreen> createState() => _FirmwareUpgradeScreenState();
}

class _FirmwareUpgradeScreenState extends State<FirmwareUpgradeScreen> {
  late String? title;
  OverlayEntry? _toastOverlayEntry;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      showCenterNotification();
    });
  }

  @override
  void dispose() {
    _toastOverlayEntry?.remove();
    _toastOverlayEntry = null;
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments as Map?;
    if (args != null) {
      title = args['title'];
    }
  }

  /// 👉 Hiển thị thông báo overlay ở giữa màn hình trong 1 giây.
  void showCenterNotification() {
    _toastOverlayEntry = OverlayEntry(
      builder:
          (context) => Positioned.fill(
            child: IgnorePointer(
              ignoring: true,
              child: Align(
                alignment: Alignment.center,
                child: Material(
                  elevation: 4,
                  color: Colors.transparent,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                    decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(8.r)),
                    child: Text(S.of(context)!.latest_version, style: TextStyle(color: AppTheme.getTextColor(context))),
                  ),
                ),
              ),
            ),
          ),
    );

    Overlay.of(context).insert(_toastOverlayEntry!);

    Future.delayed(Duration(seconds: 1)).then((_) {
      _toastOverlayEntry?.remove();
      _toastOverlayEntry = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('$title', style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 20.sp)),
        iconTheme: IconThemeData(color: AppTheme.lightSecondButtonColor),
        centerTitle: true,
      ),
      body: Container(
        child: Column(
          children: [
            // !
            Expanded(
              flex: 5,
              child: Container(
                padding: EdgeInsets.only(top: 70.h),
                width: double.infinity,
                margin: EdgeInsets.all(16.sp),
                color: Theme.of(context).cardColor,
                child: Column(
                  spacing: 10.sp,
                  children: [
                    Container(
                      decoration: BoxDecoration(shape: BoxShape.circle, color: AppTheme.lightSecondaryColor),
                      height: 120.h,
                      width: 120.w,
                      child: Icon(Icons.notifications_sharp, color: AppTheme.lightSurfaceColor, size: 60.sp),
                    ),
                    Column(
                      spacing: 3.sp,
                      children: [
                        Text(
                          "Device is already lastest version",
                          style: Theme.of(context).textTheme.displayMedium?.copyWith(fontSize: 18.sp),
                        ),
                        Text(
                          "Version 1.x.x:20250518",
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 14.sp),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // !
            Expanded(
              child: Container(
                alignment: Alignment.center,

                /// 👉 Nút xác nhận đóng màn hình sau khi xem thông tin firmware.
                child: CustomBottom(
                  vertical: 0.0,
                  title: 'Confirm',
                  onPressed: () {
                    Navigator.pop(context);
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      ScaffoldMessenger.of(context).hideCurrentSnackBar();
                    });
                  },
                  horizontal: 16.w,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
