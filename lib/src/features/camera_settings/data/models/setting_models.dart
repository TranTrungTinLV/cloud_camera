import 'package:camera_app/src/features/camera_settings/domain/entities/setting_entity.dart';
import 'package:flutter/material.dart';

class SettingModels extends SettingEntity {
  SettingModels({
    required super.title,
    super.routes,
    super.titleKey,
    super.icon,
    super.icon2,
    super.dps,
    super.description,
    super.isSwitch = false,
    super.switchValue = false,
    super.did,
  });
  factory SettingModels.fromJson(Map<String, dynamic> json) => SettingModels(
    title: json['title'],
    routes: json['routes'],
    titleKey: json['titleKey'],
    icon: IconData(json['icon'], fontFamily: 'MaterialIcons'),
    icon2: IconData(json['icon2'], fontFamily: 'MaterialIcons'),
    description: json['description'],
    isSwitch: json['isSwitch'],
    switchValue: json['switchValue'],
    did: json['did'],
    dps: json['dps'],
  );

  Map<String, dynamic> toJson() => {
    'title': title,
    'routes': routes,
    'titleKey': titleKey,
    'icon': icon?.codePoint,
    'icon2': icon2?.codePoint,
    'description': description,
    'isSwitch': isSwitch,
    'switchValue': switchValue,
    'dps': dps,
  };
}
