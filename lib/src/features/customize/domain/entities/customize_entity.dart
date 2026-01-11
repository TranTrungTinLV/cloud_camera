import 'package:camera_app/src/features/camera_settings/domain/entities/setting_entity.dart';

class CustomizeEntity extends SettingEntity {
  final bool? isWeather;
  final bool? isStatusDevice;
  final bool? isShort;
  final bool? isShowTime;
  CustomizeEntity({
    required super.title,
    super.routes,
    super.titleKey,
    required super.isSwitch,
    required super.switchValue,
    this.isWeather = false,
    this.isStatusDevice = false,
    this.isShort = false,
    this.isShowTime = false,
  });
}
