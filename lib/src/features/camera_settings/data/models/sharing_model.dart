import 'package:camera_app/src/features/camera_settings/domain/entities/setting_entity.dart';

class SharingModel extends SettingEntity {
  SharingModel({required super.title, required super.icon, required super.titleKey, super.did});
}

class ChosenSharingManagement extends SettingEntity {
  ChosenSharingManagement({
    required super.title,
    required super.titleKey,
    super.description,
    super.descriptionKey,
    super.color,
    super.did,
  });
}

class OtherSharingModel extends SettingEntity {
  OtherSharingModel({required super.title, super.icon, super.routes});
}
