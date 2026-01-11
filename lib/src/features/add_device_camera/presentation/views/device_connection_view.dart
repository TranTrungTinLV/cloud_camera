// screens/device_connection_screen.dart
import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/enums/customButtonType.dart';
import 'package:camera_app/src/features/add_device_camera/presentation/widgets/connection_line_widget.dart';
import 'package:camera_app/src/widgets/appBar/custom_appbar_widget.dart';
import 'package:camera_app/src/widgets/bottom/customBottom.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class DeviceConnectionScreen extends StatelessWidget {
  const DeviceConnectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);
    return Scaffold(
      appBar: CustomAppBar(
        onBackPressed: () {
          Navigator.pop(context);
        },
        title: localizations?.device_connection ?? "",
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            SizedBox(height: 40.h),

            // Device illustration
            Container(
              width: double.infinity,
              height: 200.h,
              decoration: BoxDecoration(color: Colors.grey[50], borderRadius: BorderRadius.circular(12.r)),
              child: Stack(
                children: [
                  // Camera device
                  Positioned(
                    left: 60.w,
                    top: 40.h,
                    child: Container(
                      width: 80.w,
                      height: 80.h,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: Icon(Icons.videocam_outlined, size: 40.r, color: Colors.grey),
                    ),
                  ),
                  // Router/device
                  Positioned(
                    right: 60.w,
                    top: 60.h,
                    child: Container(
                      width: 60.w,
                      height: 40.h,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: Icon(Icons.power_off, size: 24.r, color: Colors.grey),
                    ),
                  ),

                  // Connection lines
                  Positioned.fill(child: CustomPaint(painter: ConnectionLinePainter())),
                ],
              ),
            ),

            SizedBox(height: 30.h),

            Text(
              localizations?.device_connect_power_source ?? 'Kết nối nguồn điện',
              style: Theme.of(context).textTheme.displayMedium?.copyWith(fontSize: 18.sp),
              // style: TextStyle(fontSize: 18.sp,color: , fontWeight: FontWeight.w600),
            ),

            SizedBox(height: 20.h),

            Text(
              localizations?.optimize_device_placement ?? '',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 14.sp, height: 1.5),

              // style: TextStyle(fontSize: 14.sp, color: Colors.grey, height: 1.5),
              textAlign: TextAlign.center,
            ),

            SizedBox(height: 10.h),

            RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 14.sp, height: 1.5),

                children: [
                  TextSpan(text: localizations?.wait_until_light_changes_color ?? ''),
                  TextSpan(text: localizations?.red ?? "", style: TextStyle(color: Colors.red)),
                  TextSpan(text: localizations?.blinking ?? ""),
                ],
              ),
            ),

            const SizedBox(height: 20),

            const Spacer(),

            CustomBottom(
              title: localizations?.cont ?? 'Tiếp tục',
              onPressed: () {
                // Handle continue action
                Navigator.pushNamed(context, '/device-setup');
              },
              type: CustomButtonType.gradient,
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
