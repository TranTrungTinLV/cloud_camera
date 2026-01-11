// !Basic
import 'package:camera_app/src/features/camera_settings/data/models/setting_models.dart';
import 'package:camera_app/src/routes/app_routes.dart';
import 'package:flutter/material.dart';

// ! Alarm Settings (Cài đặt báo động)
List<SettingModels> settingAlarm = [
  SettingModels(
    title: "Cài đặt phát hiện",
    titleKey: "detection_settings",
    routes: AppRoutes.motionDetection,
    icon: Icons.person_search,
    icon2: Icons.chevron_right,
    description: "combine_apps_algorithms",
    dps: '',
  ),

  SettingModels(
    title: "Khoanh vùng đối tượng",
    titleKey: "object_zoning",
    routes: AppRoutes.objectZoning,
    icon: Icons.crop_square_outlined,
    icon2: Icons.chevron_right,
    dps: '168',
  ),
  SettingModels(
    title: "Quản lý dung lượng Pin",
    titleKey: "battery_management",
    routes: AppRoutes.powerManagement,
    icon: Icons.battery_charging_full,
    icon2: Icons.chevron_right,
    description: "cameraPatrolModeSchedule",
    dps: '146',
  ),
  SettingModels(
    title: "Tự động tuần tra",
    titleKey: "auto_patrol",
    routes: AppRoutes.autoPatrol,
    icon: Icons.rotate_right,
    icon2: Icons.chevron_right,
    description: "cameraPatrolModeSchedule",
    dps: '179',
  ),
  // SettingModels(
  //   title: "Phản hồi bằng âm thanh và ánh sáng",
  //   titleKey: "sound_light_response",
  //   routes: AppRoutes.alarmSoundSelection,
  //   icon: Icons.link,
  //   icon2: Icons.chevron_right,
  //   description: "autoAlarmWhenDetection",
  //   dps: '',
  // ),
];

// ! Storage Settings (Cài đặt lưu trữ)
List<SettingModels> settingStorageNew = [
  SettingModels(
    title: "Tình trạng lưu trữ cục bộ",
    titleKey: "setting_storage_sd",
    routes: AppRoutes.storageSD,
    icon: Icons.sd_storage,
    icon2: Icons.chevron_right,
    description: "setting_storage_sd",
    dps: '110',
  ),
];

// ! Device Settings (Cài đặt thiết bị)
List<SettingModels> settingDeviceNew = [
  SettingModels(
    title: "Chế độ riêng tư",
    titleKey: "privacy_mode",
    routes: '',
    icon: Icons.visibility,
    isSwitch: true,
    switchValue: false,
    dps: '105',
    description: "privacy_mode_description",
  ),
  SettingModels(
    title: "Chế độ ban đêm",
    titleKey: "night_vision",
    routes: AppRoutes.modeViewNight,
    icon: Icons.nightlight,
    icon2: Icons.chevron_right,
    description: "night_vision_description",
    dps: '124',
  ),
  // SettingModels(
  //   title: "Quản lý điện năng",
  //   titleKey: "power_management",
  //   routes: AppRoutes.powerManagement,
  //   icon: Icons.pin,
  //   isSwitch: true,
  //   switchValue: false,
  // ),
  SettingModels(
    title: "Chia sẻ thiết bị",
    titleKey: "share_device",
    routes: AppRoutes.sharingPermission,
    icon: Icons.share,
    icon2: Icons.chevron_right,
    dps: '',
  ),
  SettingModels(
    title: "Mạng",
    titleKey: "network",
    routes: AppRoutes.configureNetWork,
    icon: Icons.wifi,
    icon2: Icons.chevron_right,
    description: "",
    dps: '',
  ),
];
