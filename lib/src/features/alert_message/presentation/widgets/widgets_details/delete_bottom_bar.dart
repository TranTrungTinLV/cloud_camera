import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class DeleteBottomBar extends StatelessWidget {
  final VoidCallback onDeleteSelected;
  final VoidCallback? onDeleteAll;

  const DeleteBottomBar({super.key, required this.onDeleteSelected, this.onDeleteAll});

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context)!;

    return BottomAppBar(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: GestureDetector(
          onTap: onDeleteSelected,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(5.r), 
              color: AppTheme.lightPrimaryColor,
            ),
            height: 50.h,
            alignment: Alignment.center,
            child: Text(
              localizations.del_selected,
              style: Theme.of(context).textTheme.displayLarge?.copyWith(
                color: AppTheme.lightBackgroundColor,
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
