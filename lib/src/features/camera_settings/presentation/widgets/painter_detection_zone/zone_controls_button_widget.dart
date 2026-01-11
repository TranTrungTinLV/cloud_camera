// Widget for zone control buttons
import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/enums/customButtonType.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/widgets/bottom/customBottom.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ZoneControlButtons extends StatelessWidget {
  final VoidCallback onClear;
  final VoidCallback onSave;

  const ZoneControlButtons({super.key, required this.onClear, required this.onSave});

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 15.h, horizontal: 20.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          CustomBottom(
            onPressed: onClear,
            colour: AppTheme.lightTextSecondaryColor,
            width: 170.w,
            type: CustomButtonType.outline,
            horizontal: 10.w,
            vertical: 0.h,
            size: 13.sp,
            title: localizations?.del_selected_zone ?? "",
          ),
          CustomBottom(
            onPressed: onSave,
            colour: AppTheme.lightTextSecondaryColor,
            width: 170.w,
            vertical: 0.h,
            type: CustomButtonType.outline,
            horizontal: 10.w,
            size: 13.sp,
            title: localizations?.save_selected_zone ?? "",
          ),
        ],
      ),
    );
  }
}
