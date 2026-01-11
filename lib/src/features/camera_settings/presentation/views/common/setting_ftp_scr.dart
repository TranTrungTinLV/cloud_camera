/// -------------------------------------------------------------------------
/// 📁 setting_ftp_scr.dart
///
/// ✅ Mục đích:
/// Màn hình cài đặt thông tin FTP cho thiết bị.
///
/// ✅ Flow:
/// - Cho phép bật/tắt chức năng FTP.
/// - Khi bật: hiện form nhập địa chỉ server, user, password, port.
/// - Chọn chế độ FTP thường hoặc thụ động (passive mode).
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/widgets/textFeild/textFormFeild.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// ignore: must_be_immutable
class SettingFTPScreen extends StatefulWidget {
  SettingFTPScreen({super.key});
  bool isSwitched = false;
  bool isPassive = false;
  @override
  State<SettingFTPScreen> createState() => _SettingFTPScreenState();
}

class _SettingFTPScreenState extends State<SettingFTPScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          S.of(context)!.ftp_settings,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 20.sp),
        ),
        iconTheme: IconThemeData(color: AppTheme.lightSecondButtonColor),
        centerTitle: true,
      ),
      body: Container(
        padding: EdgeInsets.all(16.sp),
        child: SingleChildScrollView(
          child: Column(
            spacing: 16.sp,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    S.of(context)!.ftp_settings,
                    style: Theme.of(context).textTheme.displayMedium?.copyWith(fontSize: 16.sp),
                  ),
                  Switch(
                    value: widget.isSwitched,
                    onChanged: (value) {
                      setState(() {
                        widget.isSwitched = value;
                      });
                    },
                  ),
                ],
              ),
              if (widget.isSwitched)
                Column(
                  spacing: 16.sp,
                  children: [
                    ...List.generate(4, (index) => CustomTextFormField(label: 'a', color: AppTheme.lightTextColor)),
                    Row(
                      children: [
                        Text(S.of(context)!.passive_mode),
                        Switch(
                          value: widget.isPassive,
                          onChanged: (value) {
                            setState(() {
                              widget.isPassive = value;
                            });
                          },
                        ),
                      ],
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
