import 'package:camera_app/src/features/camera_settings/domain/entities/setting_entity.dart';

class StorageModel extends SettingEntity {
  StorageModel({
    required super.title,
    required super.description,
    super.titleKey,
    super.descriptionKey,
    super.isSwitch,
    super.switchValue,
    super.labelIcon,
    super.did,
  });
}
