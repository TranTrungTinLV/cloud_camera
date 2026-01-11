import 'package:camera_app/src/features/camera_settings/data/models/setting_warning_models.dart';
import 'package:camera_app/src/routes/app_routes.dart';
import 'package:flutter/material.dart';

List<SettingWarningModels> settingWarningScreen = [
  SettingWarningModels(
    routes: '',
    title: "Thời gian nhắn tin báo động",
    titleKey: "alarm_message_time",
    icon: Icons.arrow_forward_rounded,
    labelIcon: "1 phút",
    labelKey: "one_minute",
  ),

  SettingWarningModels(
    routes: AppRoutes.settingDetectionTime,
    title: "Cài đặt thời gian phát hiện",
    titleKey: "detection_time_setting",
    icon: Icons.arrow_forward,
  ),
  SettingWarningModels(
    routes: AppRoutes.settingDetectionArea,
    title: "Cài đặt khu vực phát hiện",
    titleKey: "detection_area_setting",
    icon: Icons.arrow_forward,
  ),
  SettingWarningModels(
    routes: AppRoutes.acousticAlarm,
    title: "Cài đặt báo động âm quang",
    titleKey: "acoustic_alarm_setting",
    icon: Icons.arrow_forward,
  ),
  SettingWarningModels(
    routes: AppRoutes.cryDetection,
    title: "Phát hiện cuộc gọi",
    titleKey: "call_detection",
    icon: Icons.arrow_forward,
  ),
  SettingWarningModels(
    routes: '',
    title: "Cài đặt báo động qua email",
    titleKey: "email_alarm_setting",
    icon: Icons.arrow_forward,
    labelIcon: "huỷ liên kết",
    labelKey: "un_link",
  ),
  SettingWarningModels(
    routes: AppRoutes.settingFTP,
    title: "Tải lên FTP",
    titleKey: "upload_FTP",
    icon: Icons.arrow_forward,
    labelIcon: "Đóng",
    labelKey: "close",
  ),
];
