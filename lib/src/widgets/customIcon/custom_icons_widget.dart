import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// ignore: camel_case_types
class columnIcons extends StatelessWidget {
  const columnIcons({
    super.key,
    this.icon,
    required this.title,
    this.color,
    this.sizeIcons,
    this.fontSize,
    this.image,
    this.spacing,
    this.textAlign,
    this.textColor,
  });
  final IconData? icon;
  final String? image;
  final double? spacing;
  final String title;
  final Color? color;
  final double? sizeIcons;
  final double? fontSize;
  final TextAlign? textAlign;
  final Color? textColor;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // onTap: () {},
      child: SingleChildScrollView(
        child: Column(
          spacing: spacing ?? 0.0,
          children: [
            icon != null
                ? Icon(icon, size: sizeIcons ?? 30.sp, color: color ?? AppTheme.lightSurfaceColor)
                : ClipRRect(
                  borderRadius: BorderRadius.circular(10.r),
                  child: Image.asset(
                    image!,
                    width: sizeIcons ?? 30.sp,
                    height: sizeIcons ?? 30.sp,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.high,
                  ),
                ),
            Text(
              title,
              textAlign: textAlign ?? TextAlign.start,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: fontSize ?? 12.sp, color: textColor),
            ),
          ],
        ),
      ),
    );
  }
}
