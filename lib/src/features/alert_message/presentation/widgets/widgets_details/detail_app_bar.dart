import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class DetailAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String weekDisplayText;
  final VoidCallback onPreviousWeek;
  final VoidCallback onNextWeek;
  final VoidCallback onWeekPickerTap;
  final bool embedded;

  const DetailAppBar({
    super.key,
    required this.weekDisplayText,
    required this.onPreviousWeek,
    required this.onNextWeek,
    required this.onWeekPickerTap,
    this.embedded = false,
  });

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context)!;

    return AppBar(

      centerTitle: false,
      title: Text(
        localizations.alert_message_title,
        style: GoogleFonts.inter(
          color: AppTheme.getTextColor(context),
          fontSize: 16.sp,
          fontWeight: FontWeight.w600,
        ),
        // overflow: TextOverflow.ellipsis,
      ),
      leadingWidth: 30.w,
      actionsPadding: EdgeInsets.only(right: 30.w),

      actions: [
        Container(
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(7.r),color: AppTheme.getCard2Color(context),),
          padding: EdgeInsets.symmetric(vertical: 1.w,horizontal: 10.h),

          child: Row(children: [
            InkWell(
              onTap: onPreviousWeek,
              child: Icon(Icons.chevron_left, size: 20.sp,  color: AppTheme.getTextColor(context)),
            ),
            GestureDetector(
              onTap: onWeekPickerTap,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                child: Text(
                  weekDisplayText,
                  style: GoogleFonts.inter(
                    color: AppTheme.getTextColor(context),
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
            InkWell(
              onTap: onNextWeek,
              child: Icon(Icons.chevron_right, size: 20.sp, color: AppTheme.getTextColor(context)),

            ),
          ],),
        )
      ],
      automaticallyImplyLeading: !embedded,
      leading:
          embedded
              ? null
              : IconButton(
                icon: Icon(Icons.arrow_back, color: AppTheme.getTextColor(context)),
                onPressed: () {
                  Navigator.pop(context);
                },
              ),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight);
}
