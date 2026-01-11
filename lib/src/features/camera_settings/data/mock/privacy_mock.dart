import 'package:camera_app/src/features/camera_settings/data/models/motion_dection_model.dart';
import 'package:camera_app/src/features/tuya_camera/domain/entities/tuya_camera_entity.dart';
import 'package:flutter/material.dart';

final List<MotionItemModel> privacyItem = [
  MotionItemModel(
    titleKey: "area_motion_detection",
    title: "Phát hiện khu vực chuyển động",
    img: 'assets/images/icons/motion_human.png',
    color: Color(0xff26BD00),
    description: "",
    route: '',
    dpCode: DpCodes.motionAreaSwitch,
    isActive: false,
  ),
];
