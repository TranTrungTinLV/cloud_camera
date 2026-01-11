import 'package:camera_app/src/features/camera_settings/domain/entities/setting_entity.dart';

class ModeActivityEntity extends SettingEntity {
  @override
  final String? descriptionKey;
  // final String channel;
  final double? frame;
  ModeActivityEntity({
    required super.title,
    required super.description,
    required super.icon,
    required super.titleKey,
    this.descriptionKey,
    required this.frame,
    // required this.channel,
    super.color,
    super.did,
  });
}

class ModeActivityModel extends ModeActivityEntity {
  @override
  final String? descriptionKey;
  ModeActivityModel({
    required super.title,
    required super.description,
    required super.icon,
    required super.titleKey,
    this.descriptionKey,
    super.color,
    super.did,
    required super.frame,
    // required super.channel,
  });
}
