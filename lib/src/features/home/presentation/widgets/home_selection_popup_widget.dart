import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HomeSelectionPopupWidget extends StatefulWidget {
  final S? localization;
  const HomeSelectionPopupWidget({super.key, this.localization});

  @override
  State<HomeSelectionPopupWidget> createState() => _HomeSelectionPopupWidgetState();
}

class _HomeSelectionPopupWidgetState extends State<HomeSelectionPopupWidget> {
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(onTap: () => Navigator.pop(context), child: Container(color: Colors.transparent)),
        ),
        // Popup positioned at top-left
        Positioned(
          top: 20.h, // Position below the header
          left: 16.w, // Left margin
          child: Material(
            color: Colors.transparent,
            child: Container(
              width: 280.w, // Fixed width
              decoration: BoxDecoration(
                color: AppTheme.getBackgroundColor(context),
                borderRadius: BorderRadius.circular(12.r),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8, offset: Offset(0, 2))],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildHomeOption(
                    title: widget.localization?.myhome ?? "Nhà của tôi",
                    isSelected: true,
                    onTap: () {
                      Navigator.pop(context);
                      // TODO: Set current home
                    },
                  ),
                  Divider(height: 1, color: Colors.grey[300]),
                  _buildHomeOption(
                    title: widget.localization?.manage_home ?? "Quản lý Nhà",
                    isSelected: false,
                    onTap: () {
                      Navigator.of(context).pop();
                      Navigator.pushNamed(context, '/home-management');
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHomeOption({required String title, required bool isSelected, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w400,
                  color: isSelected ? Color(0xFFFF9800) : AppTheme.getTextColor(context),
                ),
              ),
            ),
            if (isSelected)
              Container(
                width: 24.w,
                height: 24.h,
                decoration: BoxDecoration(color: Color(0xFFFF9800), shape: BoxShape.circle),
                child: Icon(Icons.check, color: AppTheme.getTextColor(context), size: 16.sp),
              ),
          ],
        ),
      ),
    );
  }
}
