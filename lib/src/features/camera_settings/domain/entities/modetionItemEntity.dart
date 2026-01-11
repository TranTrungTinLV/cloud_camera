import 'package:camera_app/src/features/camera_settings/data/mock/motion_detection_mock.dart';
import 'package:flutter/widgets.dart';

class MotionItemEntity {
  final String titleKey;
  final String? route;
  final String title;
  final String description;
  final String? descriptionKey;
  final MotionAction action;
  final bool? isSwitch;
  final bool isActive;
  final IconData? icon;
  final Color? color;
  final String? img;
  final String? sensivityDP;
  bool switchValue;
  final String? dpCode;

  MotionItemEntity({
    required this.titleKey,
    required this.title,
    required this.description,
    required this.isActive,
    this.descriptionKey,
    required this.route,
    this.action = MotionAction.none,
    this.icon,
    this.img,
    this.color,
    this.sensivityDP,
    this.dpCode,
    this.isSwitch = false,
    this.switchValue = false,
  });
}
