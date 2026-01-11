import 'package:camera_app/src/core/enums/customButtonType.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// ignore: must_be_immutable
class CustomBottom extends StatelessWidget {
  CustomBottom({
    super.key,
    required this.onPressed,
    required this.title,
    this.size,
    this.horizontal,
    this.vertical,
    this.backgroundColor,
    this.width,
    this.type = CustomButtonType.gradient,
    this.colour,
  });
  final VoidCallback? onPressed;
  final String title;
  final double? size;
  final double? horizontal;
  Color? colour;
  Color? backgroundColor;
  final double? width;
  final double? vertical;
  final CustomButtonType type;
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: horizontal ?? 66.w, vertical: vertical ?? 60.h),
      width: width ?? double.infinity,

      decoration:
          type == CustomButtonType.gradient
              ? BoxDecoration(
                borderRadius: BorderRadius.circular(10.r),
                gradient: LinearGradient(
                  // ignore: deprecated_member_use
                  colors: [AppTheme.lightPrimaryColor.withOpacity(1), AppTheme.lightSecondButtonColor.withOpacity(1)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              )
              : type == CustomButtonType.custom
              ? BoxDecoration(
                borderRadius: BorderRadius.circular(10.r),
                color: backgroundColor ?? AppTheme.getSurfaceColor(context),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.lightTextColor.withOpacity(0.25),
                    spreadRadius: 0,
                    blurRadius: 4,
                    offset: Offset(0, 4), // changes position of shadow
                  ),
                ],
              )
              : BoxDecoration(
                border: Border.all(color: colour ?? AppTheme.lightSurfaceColor, width: 1.5),
                borderRadius: BorderRadius.circular(10.r),
                color: backgroundColor,
              ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent, // <-- Xoá màu gốc
          shadowColor: Colors.transparent, // <-- Xoá bóng đổ
          surfaceTintColor: Colors.transparent, // <-- Cho chắc
        ),
        child: Row(
          spacing: 10.w,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                color:
                    (type == CustomButtonType.gradient)
                        ? colour ?? AppTheme.lightTextColor
                        : type == CustomButtonType.custom
                        ? colour
                        : colour ?? AppTheme.lightSurfaceColor,
                fontSize: size ?? 16.sp, // maintain scaling if needed
              ),
            ),
            if (title == 'Try now') // Check if title is 'Try now'
              Icon(Icons.arrow_forward, color: AppTheme.lightTextColor, size: 24.0),
          ],
        ),
      ),
    );
  }
}
