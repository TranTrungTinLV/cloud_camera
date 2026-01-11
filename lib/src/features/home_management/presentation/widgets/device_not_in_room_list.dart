import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/tuya_camera/domain/entities/tuya_camera_entity.dart';
import 'package:flutter/material.dart';

import 'device_item.dart';

class DeviceNotInRoomList extends StatelessWidget {
  final List<TuyaCameraEntity> devices;
  final Function(TuyaCameraEntity) onAddDevice;
  final Set<String> processingDeviceIds;
  final S localization;

  const DeviceNotInRoomList({
    super.key,
    required this.devices,
    required this.onAddDevice,
    required this.localization,
    this.processingDeviceIds = const {},
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          color: AppTheme.getSurfaceColor(context),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Text(
            localization.device_not_in_room,
            style: TextStyle(color: AppTheme.getTextColor(context), fontSize: 14, fontWeight: FontWeight.w500),
          ),
        ),
        ...devices.map((device) {
          final isLoading = processingDeviceIds.contains(device.devId);
          return DeviceItem(device: device, onAddDevice: onAddDevice, isInRoom: false, isLoading: isLoading);
        }),
      ],
    );
  }
}
