import 'dart:io'; // Thêm import này để check platform

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/utils/app_localization_ext.dart';
import 'package:camera_app/src/features/alert_message/presentation/PushMessageService.dart';
import 'package:camera_app/src/features/playback/data/datasources/alert_push_message_data_source.dart';
import 'package:camera_app/src/widgets/appBar/custom_appbar_widget.dart';
import 'package:camera_app/src/widgets/customSwitch/switch_custom.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class SettingMessageNotification extends StatefulWidget {
  const SettingMessageNotification({super.key});

  @override
  State<SettingMessageNotification> createState() => _SettingMessageNotificationState();
}

class _SettingMessageNotificationState extends State<SettingMessageNotification> {
  String? infoDevice;
  bool pushEnabled = false;
  bool deviceAlertEnabled = false;
  bool familyMsgEnabled = false;
  final PushMessageService _service = PushMessageService();
  @override
  void initState() {
    super.initState();
    checkInfoDevice();
    _loadStatuses();
  }

  Future<void> checkInfoDevice() async {
    try {
      DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();

      if (Platform.isAndroid) {
        // Xử lý cho Android
        AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
        setState(() {
          infoDevice = androidInfo.model;
        });
        debugPrint('Running on Android: ${androidInfo.model}');
      } else if (Platform.isIOS) {
        // Xử lý cho iOS
        IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
        setState(() {
          infoDevice = iosInfo.model;
        });
        debugPrint('Running on iOS: ${iosInfo.model}');
      } else {
        // Fallback cho các platform khác
        setState(() {
          infoDevice = 'Unknown Device';
        });
        debugPrint('Running on unsupported platform');
      }
    } catch (e) {
      debugPrint('Error getting device info: $e');
      setState(() {
        infoDevice = 'Unknown Device';
      });
    }
  }

  // Hàm helper để lấy default device name dựa trên platform
  String getDefaultDeviceName() {
    if (Platform.isAndroid) {
      return 'Samsung SM-A566B';
    } else if (Platform.isIOS) {
      return 'IPhone';
    } else {
      return 'Unknown Device';
    }
  }

  Future<void> _loadStatuses() async {
    try {
      final push = await _service.getPushStatus();
      final device = await _service.getDevicePushStatus();
      final family = await _service.getFamilyPushStatus();

      setState(() {
        pushEnabled = push;
        deviceAlertEnabled = device;
        familyMsgEnabled = family;
      });
    } catch (e) {
      debugPrint("Error loading push settings: $e");
    }
  }

  Future<void> _onTogglePush(bool newValue) async {
    try {
      await _service.setPushStatus(newValue);
      debugPrint("Device Info: $newValue");
      setState(() => pushEnabled = newValue);
    } catch (e) {
      debugPrint("Error setting push status: $e");
    }
  }

  Future<void> _onToggleDeviceMessage(bool newValue) async {
    try {
      await _service.setDevicePushStatus(newValue);
      setState(() => deviceAlertEnabled = newValue);
    } catch (e) {
      debugPrint("Error setting device push: $e");
    }
  }

  Future<void> _onToggleFamilyMessage(bool newValue) async {
    try {
      await _service.setFamilyPushStatus(newValue);
      setState(() => familyMsgEnabled = newValue);
    } catch (e) {
      debugPrint("Error setting family push: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final localization = S.of(context);
    return Scaffold(
      appBar: CustomAppBar(title: localization!.push_notification),
      body: Column(
        spacing: 23.h,
        children: [
          // Setup Notification Container
          Container(
            margin: EdgeInsets.only(top: 30.h),
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 18.h),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        localization.getTranslation(alertItem[0].title!),
                        style: GoogleFonts.inter(fontSize: 15.sp, fontWeight: FontWeight.w500),
                      ),
                      Text(
                        localization.getTranslation(alertItem[0].description!),
                        style: GoogleFonts.inter(fontSize: 10.sp),
                      ),
                    ],
                  ),
                ),
                CustomSwitch(
                  value: pushEnabled,
                  onChanged: (newValue) async {
                    await _onTogglePush(newValue);
                  },
                ),
              ],
            ),
          ),
          // Switch Options - Items 3-4
          Column(
            children: List.generate(alertItem.sublist(1, 3).length, (index) {
              final item = alertItem.sublist(1, 3)[index];
              return Container(
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 18.h),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            localization.getTranslation(item.title!),
                            style: GoogleFonts.inter(fontSize: 15.sp, fontWeight: FontWeight.w500),
                          ),
                          Text(
                            localization.getTranslation(item.description!),
                            style: GoogleFonts.inter(fontSize: 10.sp),
                          ),
                        ],
                      ),
                    ),
                    CustomSwitch(
                      value: item.title == 'device_message' ? deviceAlertEnabled : familyMsgEnabled,
                      onChanged: (newValue) async {
                        if (item.title == 'device_message') {
                          await _onToggleDeviceMessage(newValue);
                        } else if (item.title == 'family_message') {
                          await _onToggleFamilyMessage(newValue);
                        }
                      },
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
