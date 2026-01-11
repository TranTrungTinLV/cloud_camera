import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class DeleteConfirmationDialog extends StatelessWidget {
  final int selectedCount;
  final Set<String> selectedIds;
  final VoidCallback onConfirm;

  const DeleteConfirmationDialog({
    super.key,
    required this.selectedCount,
    required this.selectedIds,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context)!;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      alignment: Alignment.center,
      contentPadding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
      actionsPadding: EdgeInsets.only(bottom: 12.h, right: 16.w, left: 16.w),
      titlePadding: EdgeInsets.zero,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${localizations.are_you_sure_want_del} ($selectedCount) ${localizations.this_message}?',
            style: Theme.of(context).textTheme.displayMedium?.copyWith(fontSize: 14.sp, fontWeight: FontWeight.w500),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 20.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Expanded(
                child: MaterialButton(
                  height: 40.h,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
                  color: AppTheme.lightPrimaryColor,
                  onPressed: onConfirm,
                  child: Text(
                    localizations.delete,
                    style: TextStyle(color: Colors.white, fontSize: 14.sp, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: MaterialButton(
                  height: 40.h,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
                  color: AppTheme.getCard2Color(context),
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    localizations.no,
                    style: TextStyle(
                      color: AppTheme.getTextColor(context),
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
