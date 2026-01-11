import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/camera_settings/data/models/configure_network_model.dart';
import 'package:flutter/material.dart';

List<ConfigureNetworkModel> configNetworkItem = [
  ConfigureNetworkModel(
    title: "Loại mạng",
    titleKey: "network_type",
    description: "Không dây",
    decriptionKey: "wireless",
  ),
  ConfigureNetworkModel(
    title: "Chế độ Wi-fi",
    titleKey: "wifi_mode",
    description: "Chế độ thường",
    decriptionKey: "normal_mode",
  ),
];

List<ItemWifiModel> itemWifi = [
  ItemWifiModel(
    title: "Network_2.4G",
    titleKey: "wifi_name_strong",
    description: "Tín hiệu mạnh",
    decriptionKey: "strong_signal",
    color: Colors.green,
  ),
  ItemWifiModel(
    title: "HomeWiFi_5G",
    titleKey: "wifi_name_medium",
    description: "Tín hiệu trung bình",
    decriptionKey: "medium_signal",
    color: AppTheme.lightSecondButtonColor,
  ),
  ItemWifiModel(
    title: "Guest_Network",
    titleKey: "wifi_name_weak",
    description: "Tín hiệu yếu",
    decriptionKey: "weak_signal",
    color: AppTheme.lightErrorColor,
  ),
];
