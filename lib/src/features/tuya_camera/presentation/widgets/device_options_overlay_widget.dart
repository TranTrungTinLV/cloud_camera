import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/tuya_camera/di/tuya_camera_di.dart';
import 'package:camera_app/src/features/tuya_camera/presentation/bloc/update_name/update_name_bloc.dart';
import 'package:camera_app/src/features/tuya_camera/presentation/bloc/update_name/update_name_event.dart';
import 'package:camera_app/src/features/tuya_camera/presentation/bloc/update_name/update_name_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Enum các tuỳ chọn thao tác trên thiết bị
enum DeviceOption { alertInfo, messageSetting, allVideos, shareDevice, deviceDetail }

/// Widget overlay hiển thị các tuỳ chọn thao tác cho thiết bị camera
class DeviceOptionsOverlayWidget extends StatefulWidget {
  final String deviceName;
  final String? iconUrl;
  final String deviceId;
  final Function(DeviceOption, String deviceId) onOptionSelected; // Updated to pass deviceId
  final Function(String)? onNameUpdated; // Callback để update tên ở home

  const DeviceOptionsOverlayWidget({
    super.key,
    required this.deviceName,
    required this.deviceId,
    required this.onOptionSelected,
    this.iconUrl,
    this.onNameUpdated,
  });

  @override
  State<DeviceOptionsOverlayWidget> createState() => _DeviceOptionsOverlayWidgetState();
}

class _DeviceOptionsOverlayWidgetState extends State<DeviceOptionsOverlayWidget> {
  bool isEditing = false;
  late TextEditingController _controller;
  late String currentDeviceName; // State để quản lý tên hiện tại

  @override
  void initState() {
    super.initState();
    currentDeviceName = widget.deviceName; // Khởi tạo với tên ban đầu
    _controller = TextEditingController(text: currentDeviceName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<UpdateNameBloc>(create: (context) => TuyaCameraDI.updateNameBloc, child: _buildDialog(context));
  }

  Widget _buildDialog(BuildContext context) {
    final localization = S.of(context)!;
    return BlocListener<UpdateNameBloc, UpdateNameState>(
      listener: (context, state) {
        if (state is UpdateNameSuccess) {
          final newName = _controller.text.trim();
          // Cập nhật tên hiện tại trong state
          setState(() {
            currentDeviceName = newName;
            isEditing = false;
          });

          // Gọi callback để update tên ở home
          if (widget.onNameUpdated != null) {
            widget.onNameUpdated!(newName);
          }

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(localization.update_device_name_success), backgroundColor: Colors.green),
          );
        } else if (state is UpdateNameFailure) {
          setState(() {
            isEditing = false;
            _controller.text = currentDeviceName; // Reset về tên hiện tại
          });
        }
      },
      child: Dialog(
        backgroundColor: AppTheme.getBackgroundColor(context),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32.r)),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Image.network(
                      widget.iconUrl ?? 'https://via.placeholder.com/64',
                      width: 64.sp,
                      height: 64.sp,
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(Icons.videocam, size: 64.sp, color: Colors.black);
                      },
                    ),
                    SizedBox(width: 10.w),
                    _buildNameSection(),
                  ],
                ),
              ),
              SizedBox(height: 16.w),
              _buildOption(context, Icons.notifications_active, localization.alert_info, DeviceOption.alertInfo),
              _buildOption(context, Icons.settings, localization.message_setting, DeviceOption.messageSetting),
              _buildOption(context, Icons.share, localization.share_device, DeviceOption.shareDevice),
              _buildOption(context, Icons.info, localization.device_detail, DeviceOption.deviceDetail),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNameSection() {
    return BlocBuilder<UpdateNameBloc, UpdateNameState>(
      builder: (context, state) {
        final isLoading = state is UpdateNameLoading;

        return isEditing
            ? Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      autofocus: true,
                      enabled: !isLoading,
                      maxLines: 2,
                      minLines: 1,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(),
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w), // Thêm spacing
                  if (isLoading)
                    Container(
                      margin: EdgeInsets.symmetric(horizontal: 4.w),
                      child: SizedBox(width: 20.sp, height: 20.sp, child: CircularProgressIndicator(strokeWidth: 2)),
                    )
                  else
                    Row(
                      mainAxisSize: MainAxisSize.min, // Quan trọng: giới hạn kích thước
                      children: [
                        IconButton(
                          constraints: BoxConstraints(minWidth: 32.w, minHeight: 32.h), // Giới hạn kích thước button
                          padding: EdgeInsets.all(4.w),
                          icon: Icon(Icons.check, color: Colors.green, size: 20.sp),
                          onPressed: () {
                            final newName = _controller.text.trim();
                            if (newName.isNotEmpty && newName != currentDeviceName) {
                              context.read<UpdateNameBloc>().add(UpdateNameRequested(widget.deviceId, newName));
                            } else {
                              setState(() {
                                isEditing = false;
                              });
                            }
                          },
                        ),
                        IconButton(
                          constraints: BoxConstraints(minWidth: 32.w, minHeight: 32.h), // Giới hạn kích thước button
                          padding: EdgeInsets.all(4.w),
                          icon: Icon(Icons.close, color: Colors.red, size: 20.sp),
                          onPressed: () {
                            setState(() {
                              isEditing = false;
                              _controller.text = currentDeviceName;
                            });
                          },
                        ),
                      ],
                    ),
                ],
              ),
            )
            : Expanded(
              // Thêm Expanded cho trường hợp không edit
              child: Row(
                children: [
                  Expanded(
                    // Wrap Text với Expanded để tránh overflow
                    child: Text(
                      currentDeviceName,
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18.sp),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis, // Xử lý text dài
                    ),
                  ),
                  SizedBox(width: 8.w),
                  IconButton(
                    constraints: BoxConstraints(minWidth: 32.w, minHeight: 32.h),
                    padding: EdgeInsets.all(4.w),
                    icon: Icon(Icons.edit, size: 20.sp, color: Colors.grey),
                    onPressed: () {
                      setState(() {
                        isEditing = true;
                        _controller.text = currentDeviceName;
                      });
                    },
                  ),
                ],
              ),
            );
      },
    );
  }

  Widget _buildOption(BuildContext context, IconData icon, String text, DeviceOption option) {
    return ListTile(
      leading: Icon(icon, color: Colors.orange, size: 28.sp),
      title: Text(text, style: TextStyle(fontWeight: FontWeight.w500, fontSize: 16.sp)),
      trailing: Icon(Icons.chevron_right, color: AppTheme.getTextColor(context)),
      onTap: () {
        Navigator.pop(context);
        // Pass deviceId along with the selected option for navigation
        widget.onOptionSelected(option, widget.deviceId);
      },
      contentPadding: EdgeInsets.symmetric(horizontal: 0, vertical: 0),
      minLeadingWidth: 0,
    );
  }

  /// Navigation helper method - user can assign screen routes later
  /// Example usage:
  /// onOptionSelected: (option, deviceId) {
  ///   _handleNavigation(context, option, deviceId);
  /// }
  ///
  /// void _handleNavigation(BuildContext context, DeviceOption option, String deviceId) {
  ///   switch (option) {
  ///     case DeviceOption.alertInfo:
  ///       Navigator.pushNamed(context, '/alert-info', arguments: deviceId);
  ///       break;
  ///     case DeviceOption.messageSetting:
  ///       Navigator.pushNamed(context, '/message-setting', arguments: deviceId);
  ///       break;
  ///     case DeviceOption.allVideos:
  ///       Navigator.pushNamed(context, '/all-videos', arguments: deviceId);
  ///       break;
  ///     case DeviceOption.shareDevice:
  ///       Navigator.pushNamed(context, '/share-device', arguments: deviceId);
  ///       break;
  ///     case DeviceOption.deviceDetail:
  ///       Navigator.pushNamed(context, '/device-detail', arguments: deviceId);
  ///       break;
  ///   }
  /// }
}
