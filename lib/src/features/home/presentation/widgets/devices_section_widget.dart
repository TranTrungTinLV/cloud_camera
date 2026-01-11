import 'dart:io';

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/alert_message/presentation/views/detail_warning_scr.dart';
import 'package:camera_app/src/features/tuya_camera/presentation/widgets/device_card_full_widget.dart';
import 'package:camera_app/src/features/tuya_camera/presentation/widgets/device_options_overlay_widget.dart';
import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class DevicesSectionWidget extends StatefulWidget {
  final List<TuyaCameraModel> devices;
  final S? localization;
  final bool isGridMode; // Thêm parameter để quản lý chế độ hiển thị

  const DevicesSectionWidget({
    super.key,
    required this.devices,
    this.localization,
    this.isGridMode = false, // Mặc định là list mode
  });

  @override
  State<DevicesSectionWidget> createState() => _DevicesSectionWidgetState();
}

class _DevicesSectionWidgetState extends State<DevicesSectionWidget> {
  // Thêm key để force refresh grid card
  int _gridRefreshKey = 0;
  // Map để lưu tên thiết bị hiện tại cho từng device
  final Map<String, String> _deviceNames = {};

  @override
  Widget build(BuildContext context) {
    final localization = widget.localization ?? S.of(context)!;
    return _buildDevicesList(localization);
  }

  // Method để refresh grid card
  void _refreshGridCard() {
    setState(() {
      _gridRefreshKey++;
    });
  }

  Widget _buildDevicesList(S localization) {
    if (widget.devices.isEmpty) {
      return SizedBox(
        height: MediaQuery.of(context).size.height * 0.40, // 40% chiều cao màn hình
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(Icons.device_hub, size: 48.sp, color: Colors.grey),
              SizedBox(height: 16.h),
              Text(
                localization.device_empty,
                style: TextStyle(fontSize: 16.sp, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    // Kiểm tra chế độ hiển thị
    if (widget.isGridMode) {
      return _buildGridView();
    } else {
      return Column(children: widget.devices.map((device) => DeviceCardFullWidget(device: device)).toList());
    }
  }

  // Thêm method để build grid view
  Widget _buildGridView() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, // 2 cột như yêu cầu
        childAspectRatio: 0.8, // Tỷ lệ khung hình cho card
        crossAxisSpacing: 12.w, // Khoảng cách giữa các cột
        mainAxisSpacing: 12.h, // Khoảng cách giữa các hàng
      ),
      itemCount: widget.devices.length,
      itemBuilder: (context, index) {
        return _buildGridCard(widget.devices[index]);
      },
    );
  }

  // Phương thức xử lý các tùy chọn từ menu options
  void _onOptionSelected(BuildContext context, DeviceOption option, TuyaCameraModel device) async {
    switch (option) {
      case DeviceOption.deviceDetail:
        Navigator.pushNamed(context, '/settings-device', arguments: {'device': device});
        break;
      case DeviceOption.shareDevice:
        Navigator.pushNamed(context, '/sharing-permission', arguments: {'device': device});
        break;
      case DeviceOption.alertInfo:
        Navigator.push(
          context,
          MaterialPageRoute(
            builder:
                (_) => CategoryDetailScreen(
                  day: DateTime.now(),
                  title: device.name,
                  items: [], // Empty list - will be loaded by screen's bloc
                  msgSrcId: device.devId,
                  onfresh: () async {
                    // Refresh callback - can be customized if needed
                    return Future.value();
                  },
                ),
          ),
        );
        break;
      default:
        break;
    }
  }

  // Widget card cho grid view
  Widget _buildGridCard(TuyaCameraModel device) {
    return GestureDetector(
      onTap: () async {
        if (device.isOnline) {
          // Navigate đến live view giống như DeviceCardFullWidget
          final result = await Navigator.pushNamed(
            context,
            "/view-video",
            arguments: {"device": device, "devId": device.devId, "title": device.name},
          );

          // Khi quay về từ live view, refresh thumbnail giống như DeviceCardFullWidget
          if (result != null && mounted) {
            _refreshGridCard();
            print('Returned from live view for device: ${device.name}');
          }
        } else {
          // // Hiển thị thông báo cho thiết bị offline
        }
      },
      child: Container(
        key: ValueKey('grid_card_${device.devId}_$_gridRefreshKey'), // Key để force refresh
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.r),
          color: AppTheme.getCard2Color(context),
          // boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4, offset: Offset(0, 2))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image section
            Expanded(
              flex: 3,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.only(topLeft: Radius.circular(12.r), topRight: Radius.circular(12.r)),
                  color: Colors.grey[300],
                ),
                child: Stack(
                  children: [
                    // Thumbnail image với key để force refresh
                    if (device.thumbnailPath != null)
                      ClipRRect(
                        key: ValueKey('thumbnail_${device.devId}_$_gridRefreshKey'),
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(12.r),
                          topRight: Radius.circular(12.r),
                        ),
                        child: Image.file(
                          File(device.thumbnailPath!),
                          width: double.infinity,
                          height: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: Colors.grey[300],
                              child: Icon(Icons.videocam, size: 32.sp, color: Colors.grey[600]),
                            );
                          },
                        ),
                      )
                    else
                      SizedBox(),
                    // Status indicator + shared badge
                    Positioned(
                      top: 8.h,
                      left: 8.w,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                        decoration: BoxDecoration(
                          color: device.isOnline ? Colors.green : Colors.red,
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Text(
                          device.isOnline ? 'Online' : 'Offline',
                          style: TextStyle(color: Colors.white, fontSize: 10.sp, fontWeight: FontWeight.w500),
                        ),
                      ),
                    ),
                    if ((device.isShare ?? false))
                      Positioned(
                        top: 8.h,
                        right: 8.w,
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                          decoration: BoxDecoration(color: Colors.blueAccent, borderRadius: BorderRadius.circular(8.r)),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.group, color: Colors.white, size: 12.sp),
                              SizedBox(width: 4.w),
                              Text(
                                'Shared',
                                style: TextStyle(color: Colors.white, fontSize: 10.sp, fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                        ),
                      ),
                    // Options menu button (top-right corner)
                    Positioned(
                      top: 8.h,
                      right: (device.isShare ?? false) ? 10.w : 8.w, // Điều chỉnh vị trí nếu có badge shared
                      child: GestureDetector(
                        onTap: () {
                          showDialog(
                            context: context,
                            builder:
                                (_) => DeviceOptionsOverlayWidget(
                                  deviceName: _deviceNames[device.devId] ?? device.name,
                                  iconUrl: device.iconUrl,
                                  deviceId: device.devId,
                                  onOptionSelected: (option, deviceId) {
                                    _onOptionSelected(context, option, device);
                                  },
                                  onNameUpdated: (newName) {
                                    // Cập nhật tên trong state local
                                    setState(() {
                                      _deviceNames[device.devId] = newName;
                                    });
                                  },
                                ),
                          );
                        },
                        child: Container(
                          padding: EdgeInsets.all(6.w),
                          decoration: BoxDecoration(color: Colors.black.withOpacity(0.6), shape: BoxShape.circle),
                          child: Icon(Icons.more_vert, color: Colors.white, size: 16.sp),
                        ),
                      ),
                    ),
                    // Play button for online devices
                    if (device.isOnline)
                      Positioned.fill(
                        child: Center(
                          child: Container(
                            width: 40.w,
                            height: 40.h,
                            decoration: BoxDecoration(color: Colors.black.withOpacity(0.6), shape: BoxShape.circle),
                            child: Icon(Icons.play_arrow, color: Colors.white, size: 20.sp),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            // Info section
            Expanded(
              flex: 1,
              child: Container(
                padding: EdgeInsets.all(4.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _deviceNames[device.devId] ?? device.name,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.getTextColor(context),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
