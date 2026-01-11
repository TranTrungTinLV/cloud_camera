/// -------------------------------------------------------------------------
/// 📁 File: lib/src/features/videos/presentation/widgets/private_mode_notification_widget.dart
///
/// ✅ Mục đích:
/// Widget thông báo khi camera đang ở chế độ private mode.
///
/// ✅ Chức năng chính:
/// - Hiển thị thông báo rõ ràng về chế độ private đang bật
/// - Cung cấp nút để tắt chế độ private
/// - Giao diện thân thiện với người dùng
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PrivateModeNotificationWidget extends StatelessWidget {
  final TuyaCameraEntity device;
  final double height;
  final S localizations;
  const PrivateModeNotificationWidget({
    super.key,
    required this.device,
    this.height = 320,
    required this.localizations,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height.h,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.black87,
        border: Border.all(color: Colors.red.withOpacity(0.3), width: 2.w),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Icon private mode
          Container(
            padding: EdgeInsets.all(20.sp),
            decoration: BoxDecoration(color: Colors.red.withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(Icons.visibility_off, size: 30.sp, color: Colors.red),
          ),

          SizedBox(height: 10.h),

          // Text thông báo
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.sp),
            child: Column(
              children: [
                Text(
                  localizations.private_mode_is_enable,
                  style: TextStyle(color: Colors.white, fontSize: 16.sp, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: 4.h),

                Text(
                  localizations.private_mode_description,
                  style: TextStyle(color: Colors.grey[300], fontSize: 12.sp),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),

          SizedBox(height: 10.h),

          // Nút tắt chế độ private
          BlocListener<TuyaCameraBloc, TuyaCameraState>(
            listener: (context, state) {},
            child: ElevatedButton.icon(
              onPressed: () {
                context.read<TuyaCameraBloc>().add(
                  SetDpValueEvent(deviceId: device.devId, dpCode: DpCodes.basicPrivate, value: false),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 24.sp, vertical: 12.sp),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
              ),
              icon: Icon(Icons.visibility, size: 20.sp),
              label: Text(
                localizations.disable_private_mode,
                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
