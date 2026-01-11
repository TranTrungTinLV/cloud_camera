import 'dart:io';

import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

AppBar appBar(
  String? index,
  BuildContext context,
  String? did,
  TuyaCameraEntity devices,

  Function? onBackPressed, {
  VoidCallback? onTapSettingVideo,
  IconData? icon,
}) {
  debugPrint("deviceId $did");

  return AppBar(
    title: Text(
      '$index',
      style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 16.sp, fontWeight: FontWeight.w600),
    ),
    iconTheme: IconThemeData(color: AppTheme.lightSecondButtonColor),
    leading:
        index != null
            ? IconButton(
              icon: const Icon(Icons.arrow_back, color: AppTheme.lightPrimaryColor),
              onPressed: () {
                if (onBackPressed != null) {
                  onBackPressed();
                } else {
                  Navigator.pop(context);
                }
              },
            )
            : null,
    centerTitle: true,
    actions: [
      Row(
        spacing: 8.w,
        children: [
          GestureDetector(
            onTap: () {
              Navigator.pushNamed(context, '/settings-device', arguments: {'device': devices});
            },
            child: Icon(Icons.settings, color: AppTheme.lightTextSecondaryColor),
          ),
          if (icon != null && Platform.isAndroid)
            GestureDetector(onTap: onTapSettingVideo, child: Icon(icon, color: AppTheme.lightTextSecondaryColor)),
          SizedBox(),
        ],
      ),
    ],
  );
}
