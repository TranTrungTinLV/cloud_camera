import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Widget hiển thị popup menu với các tùy chọn
class MenuPopupWidget extends StatelessWidget {
  final VoidCallback? onCustomizeTap;
  final VoidCallback? onGridTap;
  final VoidCallback? onOrderDeviceTap;
  final bool isGridMode;

  const MenuPopupWidget({
    super.key,
    this.onCustomizeTap,
    this.onGridTap,
    this.onOrderDeviceTap,
    this.isGridMode = false,
  });

  @override
  Widget build(BuildContext context) {
    final localization = S.of(context)!;
    return Dialog(
      backgroundColor: AppTheme.getTopBarBackgroundColor(context),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 2.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildMenuItem(
              icon: Icons.dashboard_customize,
              title: localization.custom_mode,
              onTap: onCustomizeTap,
              context: context,
            ),
            _buildMenuItem(
              icon: isGridMode ? Icons.list : Icons.grid_4x4,
              title: isGridMode ? localization.list_view : localization.grid_view,
              onTap: onGridTap,
              context: context,
            ),
            // _buildMenuItem(
            //   icon: Icons.open_in_full,
            //   title: "Đặt hàng thiết bị",
            //   onTap: onOrderDeviceTap,
            //   context: context,
            // ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    VoidCallback? onTap,
    required BuildContext context,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.lightPrimaryColor, size: 24.sp),
      title: Text(
        title,
        style: TextStyle(color: AppTheme.getTextColor(context), fontSize: 16.sp, fontWeight: FontWeight.w600),
      ),
      onTap: onTap,
      contentPadding: EdgeInsets.symmetric(horizontal: 0, vertical: 0.h),
    );
  }
}
