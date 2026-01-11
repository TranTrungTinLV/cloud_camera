import 'package:camera_app/src/features/camera_settings/domain/entities/setting_entity.dart';

class SettingWarningModels extends SettingEntity {
  SettingWarningModels({
    required super.title,
    required super.icon,
    required super.titleKey,
    super.labelIcon,
    super.labelKey,
    super.isSwitch,
    super.switchValue,
    super.child = false,
    required super.routes,
    super.did,
  });
}
