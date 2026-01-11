import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/tuya_camera/domain/entities/tuya_camera_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'device_item.dart';

class RoomDeviceList extends StatelessWidget {
  final List<TuyaCameraEntity> devices;
  final Function(TuyaCameraEntity) onAddDevice;
  final Set<String> processingDeviceIds;

  const RoomDeviceList({
    super.key,
    required this.devices,
    required this.onAddDevice,
    this.processingDeviceIds = const {},
  });

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          color: AppTheme.getSurfaceColor(context),
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          child: Text(
            localizations.device_selected,
            style: TextStyle(color: AppTheme.getTextColor(context), fontSize: 14.sp, fontWeight: FontWeight.w500),
          ),
        ),
        if (devices.isEmpty)
          Container(
            width: double.infinity,
            color: AppTheme.getSurfaceColor(context),
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 40.h),
            child: Center(
              child: Text(
                localizations.device_select_empty,
                style: TextStyle(color: AppTheme.getTextColor(context), fontSize: 16.sp),
              ),
            ),
          ),
        ...devices.map(
          (device) => DeviceItem(
            device: device,
            onAddDevice: onAddDevice,
            isInRoom: true,
            isLoading: processingDeviceIds.contains(device.devId),
          ),
        ),
      ],
    );
  }
}
