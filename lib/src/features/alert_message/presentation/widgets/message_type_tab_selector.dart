/// message_type_tab_selector.dart
/// Widget hiển thị tab selector cho Private/System messages
library;

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';

enum MessageType { private, system }

class MessageTypeTabSelector extends StatelessWidget {
  final MessageType selectedTab;
  final ValueChanged<MessageType> onTabSelected;
  final S localization;

  const MessageTypeTabSelector({
    super.key,
    required this.selectedTab,
    required this.onTabSelected,
    required this.localization,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 10.w,
      children: [
        // Private Messages Tab
        Expanded(
          child: _buildTab(
            context: context,
            type: MessageType.private,
            icon: 'assets/images/icons/person_group.svg',
            label: localization.private_notification,
          ),
        ),
        // System Messages Tab
        Expanded(
          child: _buildTab(
            context: context,
            type: MessageType.system,
            icon: 'assets/images/icons/emoji_bell.svg',
            label: S.of(context)!.sys_message,
          ),
        ),
      ],
    );
  }

  Widget _buildTab({
    required BuildContext context,
    required MessageType type,
    required String icon,
    required String label,
  }) {
    final isSelected = selectedTab == type;

    return GestureDetector(
      onTap: () => onTabSelected(type),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14.r),
          color: isSelected ? AppTheme.lightPrimaryColor.withOpacity(0.1) : Theme.of(context).cardColor,
          border: isSelected ? Border.all(color: AppTheme.lightPrimaryColor, width: 2) : null,
        ),
        padding: EdgeInsets.all(15.sp),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Column(
              spacing: 14.h,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(left: 5.w),
                  child: SvgPicture.asset(
                    icon,
                    colorFilter:
                        isSelected ? const ColorFilter.mode(AppTheme.lightPrimaryColor, BlendMode.srcIn) : null,
                  ),
                ),
                Text(
                  label,
                  style: GoogleFonts.inter(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? AppTheme.lightPrimaryColor : null,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
