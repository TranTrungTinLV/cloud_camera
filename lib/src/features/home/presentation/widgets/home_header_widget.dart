// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/home/presentation/widgets/home_selection_popup_widget.dart';
import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:camera_app/src/routes/app_routes.dart';
import 'package:camera_app/src/widgets/popUpMenu.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// ignore: must_be_immutable
class HomeHeaderWidget extends StatelessWidget {
  final S? localization;
  bool? showHome;
  List<TuyaCameraModel> devices;
  HomeHeaderWidget({super.key, this.localization, this.showHome = true, required this.devices});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => showHome! ? _showHomeSelectionPopup(context) : null,
              child: Row(
                children: [
                  Text(
                    localization?.myhome ?? "Nhà của tôi",
                    style: TextStyle(
                      color: AppTheme.getTextColor(context),
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(width: 4.w),
                  Icon(Icons.keyboard_arrow_down, color: AppTheme.getIconColor(context), size: 20.sp),
                ],
              ),
            ),
          ),
          Row(
            children: [
              IconButton(
                icon: Icon(Icons.grid_view_outlined, color: AppTheme.lightTextSecondaryColor, size: 24.sp),
                onPressed: () {
                  Navigator.pushNamed(context, AppRoutes.mutipleTracking, arguments: {'devices': devices});
                },
              ),
              _buildAddDeviceButton(context),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAddDeviceButton(BuildContext context) {
    final localization = S.of(context)!;

    return PopUpMenuButton(
      icon: Icons.add,
      items: [
        // PopupMenuItem(
        //   value: 'enterCode',
        //   child: _buildMenuItemRow(Icons.password_rounded, localization.enter_code, context),
        // ),
        PopupMenuItem(
          value: 'AddDevice4G',
          child: _buildMenuItemRow(Icons.qr_code, localization.popup_add_device_4g ?? "Thêm thiết bị 4G", context),
          onTap: () {},
        ),
        PopupMenuItem(
          value: 'bluetooth_Device',
          onTap: () {},
          child: _buildMenuItemRow(Icons.bluetooth, localization.bluetooth_device ?? "Thiết bị Bluetooth", context),
        ),
        PopupMenuItem(
          value: 'addDevice',
          onTap: () {},
          child: _buildMenuItemRow(Icons.touch_app, localization.popup_add_device ?? "Thêm thiết bị", context),
        ),
        PopupMenuItem(
          value: 'scanQR',
          child: _buildMenuItemRow(Icons.qr_code_scanner_rounded, localization.popup_scan_qr, context),
        ),
      ],
      onSelected: (value) => _handleMenuSelection(context, value),
    );
  }

  Widget _buildMenuItemRow(IconData icon, String text, BuildContext context) {
    return Row(
      spacing: 12.w,
      children: [
        Icon(icon, size: 20.sp, color: AppTheme.getTextColor(context)),
        Expanded(child: Text(text, style: TextStyle(fontSize: 14.sp, color: AppTheme.getTextColor(context)))),
      ],
    );
  }

  void _handleMenuSelection(BuildContext context, String value) {
    switch (value) {
      case 'enterCode':
        Navigator.pushNamed(context, AppRoutes.enterCode);
        break;
      case 'addDevice':
        Navigator.pushNamed(context, AppRoutes.deviceConnection);
        break;
      case 'bluetooth_Device':
        Navigator.pushNamed(context, '/bluetooth-device');
        break;
      case 'AddDevice4G':
        Navigator.pushNamed(context, '/add-device-4g');
        break;
      case 'scanQR':
        Navigator.pushNamed(context, AppRoutes.scanQR);
        break;
      default:
        break;
    }
  }

  void _showHomeSelectionPopup(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.3),
      builder: (BuildContext context) {
        return HomeSelectionPopupWidget(localization: localization);
      },
    );
  }
}
