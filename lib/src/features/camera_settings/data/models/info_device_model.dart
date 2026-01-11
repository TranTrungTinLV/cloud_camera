import 'package:camera_app/src/features/camera_settings/domain/entities/setting_entity.dart';

class InfoDeviceModel extends SettingEntity {
  InfoDeviceModel({
    required super.title,
    super.routes,
    required super.descriptionKey,
    super.did,
    super.hasCopy,
    super.id, // 🆕 Thêm id parameter
  });
}
