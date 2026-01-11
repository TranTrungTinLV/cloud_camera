import 'package:camera_app/src/features/customize/domain/entities/customize_entity.dart';

class CustomizeHomeModel extends CustomizeEntity {
  CustomizeHomeModel({
    required super.title,
    required super.isSwitch,
    required super.switchValue,
    super.isWeather,
    super.isShort,
    super.isShowTime,
    super.isStatusDevice,
  });
}
