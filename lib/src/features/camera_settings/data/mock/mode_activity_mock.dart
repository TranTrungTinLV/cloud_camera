import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/camera_settings/data/models/mode_activity_model.dart';
import 'package:flutter/material.dart';

List<ModeActivityEntity> modeActivity = [
  ModeActivityModel(
    title: "Chế độ hiệu suất",
    titleKey: "performance_mode",
    description: "Tốc độ khung hình AOV là 1/2fps, video chiếm nhiều dung lượng và tiêu thụ nhiều điện năng",
    descriptionKey: "performance_mode_description",
    icon: Icons.speed,
    frame: 0.5,
  ),
  ModeActivityModel(
    title: "Đầy đủ màu sắc thông minh",
    titleKey: "smart_full_color_mode",
    description: "Tốc độ khung hình AOV 1/5fps, quay video chiếm ít dung lượng hơn và tiêu thụ điện năng thấp",
    descriptionKey: "smart_full_color_description",
    icon: Icons.battery_full,
    color: Colors.green,
    frame: 0.2,
  ),
  ModeActivityModel(
    title: "Chế độ tùy chỉnh",
    titleKey: "custom_mode",
    description: "",

    icon: Icons.settings_input_component_sharp,
    color: AppTheme.lightSecondButtonColor,
    frame: null,
  ),
];
