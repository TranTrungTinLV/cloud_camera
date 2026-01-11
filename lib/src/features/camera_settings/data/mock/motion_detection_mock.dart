import 'package:camera_app/src/features/camera_settings/data/models/motion_dection_model.dart';
import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:camera_app/src/routes/app_routes.dart';
import 'package:flutter/material.dart';

enum MotionAction { showBottomSheet, none }

final List<MotionItemModel> motionItems = [
  MotionItemModel(
    titleKey: "motion_detected",
    title: "Đã phát hiện chuyển động",
    img: 'assets/images/icons/sneaker-move-fill.png',
    description: "motionRecordingToggle",
    color: Color(0xffD76B00),
    isActive: false,
    switchValue: true,
    route: AppRoutes.motionDetected,
    isSwitch: true,
    dpCode: DpCodes.motionSwitch, // ✅
    sensivityDP: '106',
  ),

  MotionItemModel(
    titleKey: "human_filter",
    title: "",
    icon: Icons.directions_run_outlined,
    color: Color(0xffFFCA76),
    description: "enable_humanoid_filter",
    isActive: false,
    switchValue: true,
    route: AppRoutes.motionDetected,
    isSwitch: true,
    dpCode: DpCodes.humanoidFilter,
  ),
  MotionItemModel(
    titleKey: "noise_detection",
    title: "Phát hiện tiếng ồn",
    img: 'assets/images/icons/noisy.png',
    sensivityDP: '140',
    color: Colors.white,
    description: "",
    isActive: false,
    switchValue: true,
    route: AppRoutes.motionDetected,
    isSwitch: true,
    dpCode: DpCodes.decibelSwitch,
  ),

  MotionItemModel(
    titleKey: "vehicle_detection",
    title: "Phát hiện phương tiện",
    icon: Icons.directions_car_rounded,
    color: Color(0xff26BD00),
    description: "",
    route: AppRoutes.vehicleDetection,
    switchValue: true,
    isActive: true,
    isSwitch: true,
  ),

  //! update
  MotionItemModel(
    titleKey: "human_intrusion_detection",
    title: "Phát hiện xâm nhập ( Con người )",
    img: 'assets/images/icons/motion_human.png',
    color: Color(0xffD76B00),
    description: "",
    isActive: false,
    switchValue: false,
    route: '',
    isSwitch: false,
  ),
  MotionItemModel(
    titleKey: "vehicle_intrusion_detection",
    title: "Phát hiện xâm nhập phương tiện",
    img: 'assets/images/icons/map_car-wash.png',
    color: Color(0xff994D00),
    route: '',
    description: "",
    switchValue: false,
    isActive: false,
    isSwitch: false,
  ),
  MotionItemModel(
    titleKey: "virtual_fence_detection",
    title: "Phát hiện vượt qua hàng rào ảo",
    route: '',
    img: 'assets/images/icons/fence_detection.png',
    color: Color(0xff994D00),
    description: "",
    isActive: false,
    switchValue: false,
    isSwitch: false,
  ),

  MotionItemModel(
    titleKey: "loitering_detection",
    title: "Phát hiện có người lảng vảng",
    img: 'assets/images/icons/run-fast.png',
    color: Color(0xffD00407),
    description: "",
    switchValue: false,
    isActive: false,
    isSwitch: false,
    route: '',
  ),

  MotionItemModel(
    titleKey: "detection_sensivity",
    route: '/detection_sensivity',
    title: "Phát hiện độ nhạy",
    description: "3",
    descriptionKey: "3",
    isActive: false,
  ),
  MotionItemModel(
    route: '/discovery_calendar',
    titleKey: "discovery_calendar",
    title: "Lịch phát hiện",
    description: "Cả ngày",
    descriptionKey: "all_day",
    isActive: false,
  ),
];
