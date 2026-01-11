import 'package:camera_app/src/features/customize/data/models/costomize_home_screen.dart';
import 'package:camera_app/src/features/customize/domain/entities/customize_entity.dart';

List<CustomizeEntity> optionCostomize = [
  CustomizeHomeModel(title: 'manage_home', isSwitch: true, switchValue: true, isWeather: false),
  CustomizeHomeModel(title: 'device_status', isSwitch: true, switchValue: true, isStatusDevice: false),
  CustomizeHomeModel(title: 'shortcut', isSwitch: true, switchValue: true, isShort: false),
  CustomizeHomeModel(title: 'show_time', isSwitch: true, switchValue: true, isShowTime: false),
];
