import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Function? onBackPressed;
  final String title;
  final Color? color;
  const CustomAppBar({super.key, this.onBackPressed, required this.title, this.color});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title, style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 20.sp)),
      systemOverlayStyle: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark, // Icon màu tối cho nền sáng
        statusBarBrightness: Brightness.light, // iOS
      ),
      backgroundColor: color ?? AppTheme.getBackgroundColor(context),
      iconTheme: const IconThemeData(color: AppTheme.lightSecondButtonColor),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: AppTheme.lightSecondButtonColor),
        onPressed: () {
          if (onBackPressed != null) {
            onBackPressed!();
          } else {
            Navigator.pop(context);
          }
        },
      ),
    );
  }
}
