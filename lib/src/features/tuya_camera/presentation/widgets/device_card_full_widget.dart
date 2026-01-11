import 'dart:io';

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/alert_message/presentation/views/detail_warning_scr.dart';
import 'package:camera_app/src/features/tuya_camera/presentation/widgets/device_options_overlay_widget.dart';
import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class DeviceCardFullWidget extends StatefulWidget {
  final TuyaCameraModel device;
  final Function(String deviceId, String newName)? onDeviceNameUpdated;

  const DeviceCardFullWidget({super.key, required this.device, this.onDeviceNameUpdated});

  @override
  State<DeviceCardFullWidget> createState() => _DeviceCardFullWidgetState();
}

class _DeviceCardFullWidgetState extends State<DeviceCardFullWidget> {
  late String currentDeviceName;
  String? currentThumbnailPath;
  bool isLoadingThumbnail = false;
  int thumbnailRefreshKey = 0; // Key để force refresh image

  @override
  void initState() {
    super.initState();
    currentDeviceName = widget.device.name;
    currentThumbnailPath = widget.device.thumbnailPath;
  }

  @override
  void didUpdateWidget(DeviceCardFullWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Cập nhật khi device thay đổi
    if (oldWidget.device.name != widget.device.name) {
      currentDeviceName = widget.device.name;
    }
    if (oldWidget.device.thumbnailPath != widget.device.thumbnailPath) {
      currentThumbnailPath = widget.device.thumbnailPath;
    }
  }

  // Hàm refresh thumbnail
  void _refreshThumbnail() {
    setState(() {
      isLoadingThumbnail = true;
    });

    // Clear image cache nếu có
    if (currentThumbnailPath != null) {
      final file = File(currentThumbnailPath!);
      if (file.existsSync()) {
        // Clear Flutter's image cache cho file này
        FileImage(file).evict();
      }
    }

    // Delay nhỏ để đảm bảo file thumbnail đã được tạo mới
    Future.delayed(Duration(milliseconds: 1000), () {
      if (mounted) {
        setState(() {
          // Force refresh bằng cách clear cache và reload
          currentThumbnailPath = widget.device.thumbnailPath;
          thumbnailRefreshKey++; // Increment key để force rebuild
          isLoadingThumbnail = false;
        });
      }
    });
  }

  // Method public để có thể gọi từ bên ngoài
  void refreshThumbnail() {
    _refreshThumbnail();
  }

  void onOptionSelected(BuildContext context, DeviceOption option) async {
    switch (option) {
      case DeviceOption.deviceDetail:
        Navigator.pushNamed(context, '/settings-device', arguments: {'device': widget.device});
        break;
      case DeviceOption.shareDevice:
        Navigator.pushNamed(context, '/sharing-permission', arguments: {'device': widget.device});
      case DeviceOption.alertInfo:
        // Import required
        Navigator.push(
          context,
          MaterialPageRoute(
            builder:
                (_) => CategoryDetailScreen(
                  day: DateTime.now(),
                  title: widget.device.name,
                  items: [], // Empty list - will be loaded by screen's bloc
                  msgSrcId: widget.device.devId,
                  onfresh: () async {
                    // Refresh callback - can be customized if needed
                    return Future.value();
                  },
                ),
          ),
        );
        break;
      case DeviceOption.messageSetting:
        Navigator.pushNamed(context, '/setting-message-notification', arguments: {'device': widget.device});
        break;
      default:
        break;
    }
  }

  // Hàm xây dựng widget hình ảnh từ thumbnail
  Widget _buildImageWidget(String? thumbnailPath, bool isLoading) {
    if (isLoading || isLoadingThumbnail) {
      return Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(12.r), color: Colors.grey[300]),
        child: Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Colors.orange))),
      );
    }

    // Sử dụng currentThumbnailPath thay vì thumbnailPath trực tiếp
    final pathToUse = currentThumbnailPath ?? thumbnailPath;

    // Nếu thumbnailPath hợp lệ và file tồn tại, hiển thị hình ảnh
    if (pathToUse != null && File(pathToUse).existsSync()) {
      return Container(
        key: ValueKey('${pathToUse}_$thumbnailRefreshKey'), // Key unique để force rebuild
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.r),
          image: DecorationImage(image: FileImage(File(pathToUse)), fit: BoxFit.cover),
        ),
      );
    }

    // Fallback: Hiển thị placeholder nếu không tìm thấy thumbnail
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.r),
        color: Colors.grey[200],
        // image: DecorationImage(image: AssetImage('assets/images/house_placeholder.jpg'), fit: BoxFit.cover),
      ),
      child: Center(child: Icon(Icons.videocam, size: 40.sp, color: Colors.grey[400])),
    );
  }

  @override
  Widget build(BuildContext context) {
    String? thumbnailPath = widget.device.thumbnailPath;
    bool isLoading = false;
    final localizations = S.of(context);
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(color: AppTheme.getCard2Color(context), borderRadius: BorderRadius.circular(12.r)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12.r),
              color: AppTheme.getCard2Color(context),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2.0, horizontal: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // !
                  Text(
                    currentDeviceName, // Sử dụng currentDeviceName thay vì device.name
                    style: GoogleFonts.inter(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.getTextColor(context),
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        width: 10.w,
                        height: 10.h,
                        decoration: BoxDecoration(
                          color: widget.device.isOnline ? Colors.green : Colors.red,
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: 16.w),
                      Icon(Icons.cloud, color: Colors.orange, size: 24.sp),
                      SizedBox(width: 16.w),
                      IconButton(
                        icon: Icon(Icons.menu_open, color: AppTheme.getTextColor(context), size: 24.sp),
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder:
                                (_) => DeviceOptionsOverlayWidget(
                                  deviceName: currentDeviceName,
                                  iconUrl: widget.device.iconUrl,
                                  deviceId: widget.device.devId,
                                  onOptionSelected: (option, deviceId) {
                                    onOptionSelected(context, option);
                                  },
                                  onNameUpdated: (newName) {
                                    // Cập nhật tên trong state local
                                    setState(() {
                                      currentDeviceName = newName;
                                    });
                                    // Thông báo về parent widget (home screen)
                                    if (widget.onDeviceNameUpdated != null) {
                                      widget.onDeviceNameUpdated!(widget.device.devId, newName);
                                    }
                                  },
                                ),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 8.h),
          GestureDetector(
            onTap: () async {
              debugPrint(
                'Tapped on device: ${widget.device.name}, isOnline: ${widget.device.isOnline}, devId: ${widget.device.devId}, homeId: ${widget.device.homeId}',
              );
              if (widget.device.isOnline) {
                // Navigate và chờ kết quả
                final result = await Navigator.pushNamed(
                  context,
                  "/view-video",
                  arguments: {"device": widget.device, "devId": widget.device.devId, "title": currentDeviceName},
                );

                // Khi quay về từ live view, refresh thumbnail
                if (result != null || mounted) {
                  _refreshThumbnail();
                }
              }
            },
            child: Container(
              height: 220.h,
              padding: EdgeInsets.all(2.0),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(12.r), color: Colors.grey[300]),
              child: Stack(
                children: [
                  // Background image - thumbnail or placeholder
                  _buildImageWidget(thumbnailPath, isLoading),
                  if ((widget.device.isShare ?? false))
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
                  // Gradient overlay
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12.r),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black.withOpacity(0.7)],
                      ),
                    ),
                  ),
                  // Status indicator for offline devices
                  if (!widget.device.isOnline)
                    Positioned(
                      top: 12.h,
                      left: 12.w,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.7),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6.w,
                              height: 6.h,
                              decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                            ),
                            SizedBox(width: 4.w),
                            Text(
                              localizations?.offline ?? "Ngoại tuyến",
                              style: TextStyle(color: Colors.white, fontSize: 12.sp),
                            ),
                          ],
                        ),
                      ),
                    ),
                  // Play icon for online devices (center of the image)
                  if (widget.device.isOnline)
                    Positioned.fill(
                      child: Center(
                        child: Container(
                          width: 60.w,
                          height: 60.h,
                          decoration: BoxDecoration(color: Colors.black.withOpacity(0.6), shape: BoxShape.circle),
                          child: Icon(Icons.play_arrow, color: Colors.white, size: 30.sp),
                        ),
                      ),
                    ),
                  // Center text for offline devices
                  if (!widget.device.isOnline)
                    Positioned.fill(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(height: 8.h),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                              decoration: BoxDecoration(
                                color: Colors.orange.withOpacity(0.9),
                                borderRadius: BorderRadius.circular(20.r),
                              ),
                              child: Text(
                                localizations?.help ?? "Trợ giúp",
                                style: TextStyle(color: Colors.white, fontSize: 12.sp, fontWeight: FontWeight.w500),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
