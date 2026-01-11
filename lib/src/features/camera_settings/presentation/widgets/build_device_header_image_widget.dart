import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class BuildDeviceHeaderImageWidget extends StatefulWidget {
  final TuyaCameraModel device;
  const BuildDeviceHeaderImageWidget({super.key, required this.device});

  @override
  State<BuildDeviceHeaderImageWidget> createState() => _BuildDeviceHeaderImageWidgetState();
}

class _BuildDeviceHeaderImageWidgetState extends State<BuildDeviceHeaderImageWidget> {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(width: 24.w),
        // Icon camera PTZ
        SizedBox(
          width: 80.w,
          height: 80.h,
          child: Image.network(
            widget.device.iconUrl ?? '',

            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Icon(Icons.camera_alt, size: 32.sp, color: Colors.white),
          ),
        ),
        SizedBox(width: 16.w),
        // Tên device
        Expanded(
          child: Text(
            widget.device.name,
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold, color: AppTheme.getTextColor(context)),
          ),
        ),
      ],
    );
  }
}
