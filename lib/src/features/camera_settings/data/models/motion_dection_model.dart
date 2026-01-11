import 'package:camera_app/src/features/camera_settings/data/mock/motion_detection_mock.dart';
import 'package:camera_app/src/features/camera_settings/domain/entities/modetionItemEntity.dart';

class MotionItemModel extends MotionItemEntity {
  MotionItemModel({
    required super.titleKey,
    required super.title,
    required super.description,
    required super.route,
    super.descriptionKey,
    super.sensivityDP,
    super.isSwitch = false,
    super.action = MotionAction.none,
    super.icon,
    super.dpCode,
    super.img,
    super.color,
    super.switchValue = false,
    required super.isActive,
  });

  // (Tùy chọn) Nếu cần convert từ JSON:
  factory MotionItemModel.fromJson(Map<String, dynamic> json) => MotionItemModel(
    titleKey: json['titleKey'],
    title: json['title'],
    description: json['description'],
    descriptionKey: json['descriptionKey'],
    isSwitch: json['isSwitch'],
    dpCode: json['dpCode'],
    color: json['color'],
    route: json['route'],
    switchValue: json['switchValue'],
    icon: json['icon'],
    img: json['img'],
    action: MotionAction.values.firstWhere((e) => e.name == json['action'], orElse: () => MotionAction.none),
    isActive: json['isActive'],
  );
}
