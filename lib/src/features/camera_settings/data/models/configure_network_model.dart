import 'package:camera_app/src/features/camera_settings/domain/entities/setting_entity.dart';
import 'package:flutter/material.dart';

class ConfigureNetworkModel extends SettingEntity {
  ConfigureNetworkModel({
    required super.title,
    required super.description,
    required super.titleKey,
    this.decriptionKey,
    super.did,
  });
  final String? decriptionKey;
}

class ItemWifiModel extends SettingEntity {
  ItemWifiModel({
    required super.title,
    required super.description,
    required this.color,
    required super.titleKey,
    this.decriptionKey,
    super.did,
  });
  @override
  final Color color;
  final String? decriptionKey;
}
