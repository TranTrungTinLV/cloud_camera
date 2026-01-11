import 'package:cached_network_image/cached_network_image.dart';
import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/features/add_device_camera/domain/entities/ble_device.dart';
import 'package:camera_app/src/features/add_device_camera/presentation/utils/displaystatusBLE.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class DeviceCardWidget extends StatelessWidget {
  final BleDevice device;
  final Function connectToDevice;

  const DeviceCardWidget({
    super.key,
    required this.device,
    required this.connectToDevice,
  });

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);

    return Container(
      padding: EdgeInsets.all(16.sp),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFF3A3A3A), width: 1),
      ),
      child: Row(
        children: [
          // Device icon - hiển thị từ cloud nếu có
          _buildDeviceIcon(),

          SizedBox(width: 16.w),

          // Device info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Tên thiết bị - ưu tiên từ cloud, fallback to productId
                Text(
                  device.name ?? 'Device ${device.productId.substring(0, 8.clamp(0, device.productId.length))}',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),

                SizedBox(height: 4.h),

                // Product ID
                Text(
                  'ID: ${device.productId}',
                  style: TextStyle(color: const Color(0xFF888888), fontSize: 11.sp),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),

                SizedBox(height: 2.h),

                // Device type và badges
                Row(
                  children: [
                    // Device type
                    Flexible(
                      child: Text(
                        mapBLEdeviceType(context, device.deviceType.toString()) ?? '',
                        style: TextStyle(color: const Color(0xFF888888), fontSize: 11.sp),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),

                    // Badge cho loại thiết bị
                    if (device.isPureBle) ...[
                      SizedBox(width: 8.w),
                      _buildBadge('BLE', Colors.blue),
                    ] else if (device.isComboDevice) ...[
                      SizedBox(width: 8.w),
                      _buildBadge('WiFi', Colors.green),
                    ],

                    // Badge 5G
                    if (device.isSupport5G) ...[
                      SizedBox(width: 4.w),
                      _buildBadge('5G', Colors.purple),
                    ],
                  ],
                ),
              ],
            ),
          ),

          SizedBox(width: 12.w),

          // Connect button
          GestureDetector(
            onTap: () => connectToDevice(device),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
              decoration: BoxDecoration(
                color: const Color(0xFFE85A2B),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Text(
                localizations?.connect_device.replaceAll('...', '') ?? 'Kết nối',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Build device icon - từ cloud hoặc default
  Widget _buildDeviceIcon() {
    // Nếu có iconUrl từ cloud
    if (device.iconUrl != null && device.iconUrl!.isNotEmpty) {
      return Container(
        width: 50.sp,
        height: 50.sp,
        decoration: BoxDecoration(
          color: const Color(0xFFE85A2B).withOpacity(0.1),
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8.r),
          child: CachedNetworkImage(
            imageUrl: device.iconUrl!,
            fit: BoxFit.cover,
            placeholder: (context, url) => Icon(
              Icons.videocam,
              size: 24.sp,
              color: const Color(0xFFE85A2B),
            ),
            errorWidget: (context, url, error) => Icon(
              Icons.videocam,
              size: 24.sp,
              color: const Color(0xFFE85A2B),
            ),
          ),
        ),
      );
    }

    // Default icon
    return Container(
      width: 50.sp,
      height: 50.sp,
      decoration: BoxDecoration(
        color: const Color(0xFFE85A2B).withOpacity(0.2),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Icon(
        device.isPureBle ? Icons.bluetooth : Icons.videocam,
        size: 24.sp,
        color: const Color(0xFFE85A2B),
      ),
    );
  }

  /// Build small badge
  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(4.r),
        border: Border.all(color: color.withOpacity(0.5), width: 0.5),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 9.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
