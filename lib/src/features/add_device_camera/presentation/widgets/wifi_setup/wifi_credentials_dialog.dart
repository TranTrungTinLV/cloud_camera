// lib/widgets/wifi_credentials_dialog.dart

import 'dart:io';

import 'package:camera_app/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class WiFiCredentialsDialog extends StatefulWidget {
  final String initialSsid;
  final String initialPassword;
  final TextEditingController? externalSsidController;
  final Function(String ssid, String password) onCredentialsSubmitted;
  final Widget childAndroidWifi;
  const WiFiCredentialsDialog({
    super.key,
    required this.initialSsid,
    required this.initialPassword,
    required this.onCredentialsSubmitted,
    this.externalSsidController,
    required this.childAndroidWifi,
  });

  @override
  State<WiFiCredentialsDialog> createState() => _WiFiCredentialsDialogState();
}

class _WiFiCredentialsDialogState extends State<WiFiCredentialsDialog> {
  late TextEditingController ssidController = TextEditingController(text: widget.initialSsid);
  late TextEditingController passwordController = TextEditingController(text: widget.initialPassword);
  bool obscurePassword = true;
  @override
  void initState() {
    super.initState();
    ssidController = TextEditingController(text: widget.initialSsid);
    passwordController = TextEditingController(text: widget.initialPassword);
    ssidController = widget.externalSsidController ?? TextEditingController(text: widget.initialSsid);
  }

  @override
  void dispose() {
    ssidController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);

    return StatefulBuilder(
      builder: (context, setDialogState) {
        return AlertDialog(
          backgroundColor: const Color(0xFF2A2A2A),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
          title: Row(
            children: [
              Icon(Icons.wifi, color: const Color(0xFFE85A2B), size: 24.sp),
              SizedBox(width: 8.w),
              Text(
                S.of(context)!.configure_wifi,
                style: TextStyle(color: Colors.white, fontSize: 18.sp, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  localizations?.just_24g_network ?? "Chỉ hỗ trợ mạng 2.4G",
                  style: TextStyle(color: Color(0xFFE85A2B), fontSize: 14.sp),
                ),
                SizedBox(height: 16.h),

                // SSID TextField
                Text(
                  localizations?.wifi_ssid ?? "Tên WiFi (SSID)",
                  style: TextStyle(color: Colors.white, fontSize: 14.sp, fontWeight: FontWeight.w500),
                ),

                SizedBox(height: 8.h),
                Platform.isIOS
                    ? TextField(
                      controller: ssidController,
                      style: TextStyle(color: Colors.white, fontSize: 14.sp),
                      decoration: InputDecoration(
                        hintText: localizations?.wifi_placeholder ?? 'Nhập tên WiFi',
                        hintStyle: TextStyle(color: Colors.white38, fontSize: 14.sp),
                        fillColor: const Color(0xFF1A1A1A),
                        filled: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: const BorderSide(color: Color(0xFF404040)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: const BorderSide(color: Color(0xFF404040)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: const BorderSide(color: Color(0xFFE85A2B)),
                        ),
                        prefixIcon: Icon(Icons.wifi, color: Colors.white54, size: 20.sp),
                        contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
                      ),
                    )
                    : widget.childAndroidWifi,
                SizedBox(height: 16.h),

                // Password TextField
                Text(
                  localizations?.wifi_password ?? 'Mật khẩu WiFi',
                  style: TextStyle(color: Colors.white, fontSize: 14.sp, fontWeight: FontWeight.w500),
                ),
                SizedBox(height: 8.h),
                TextField(
                  controller: passwordController,
                  obscureText: obscurePassword,
                  style: TextStyle(color: Colors.white, fontSize: 14.sp),
                  decoration: InputDecoration(
                    hintText: localizations?.wifi_password_placeholder ?? 'Nhập mật khẩu WiFi',
                    hintStyle: TextStyle(color: Colors.white38, fontSize: 14.sp),
                    fillColor: const Color(0xFF1A1A1A),
                    filled: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                      borderSide: const BorderSide(color: Color(0xFF404040)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                      borderSide: const BorderSide(color: Color(0xFF404040)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                      borderSide: const BorderSide(color: Color(0xFFE85A2B)),
                    ),
                    prefixIcon: Icon(Icons.lock_outline, color: Colors.white54, size: 20.sp),
                    suffixIcon: IconButton(
                      icon: Icon(
                        obscurePassword ? Icons.visibility : Icons.visibility_off,
                        color: Colors.white54,
                        size: 20.sp,
                      ),
                      onPressed: () {
                        setDialogState(() {
                          obscurePassword = !obscurePassword;
                        });
                      },
                    ),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(localizations?.cancel ?? 'Hủy', style: TextStyle(color: Colors.white54, fontSize: 14.sp)),
            ),
            ElevatedButton(
              onPressed: () {
                final ssid = ssidController.text.trim();
                final password = passwordController.text.trim();

                if (ssid.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(localizations?.ssid_empty ?? 'Vui lòng nhập tên WiFi'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }

                if (password.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(localizations?.wifi_input_password ?? 'Vui lòng nhập mật khẩu WiFi'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }

                // Đóng dialog trước khi gọi callback
                Navigator.of(context).pop();

                // Sau đó mới gọi callback với delay nhỏ để đảm bảo dialog đã đóng hoàn toàn
                Future.microtask(() {
                  widget.onCredentialsSubmitted(ssid, password);
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE85A2B),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              ),
              child: Text(
                localizations?.device_connection ?? 'Kết nối',
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        );
      },
    );
  }
}
