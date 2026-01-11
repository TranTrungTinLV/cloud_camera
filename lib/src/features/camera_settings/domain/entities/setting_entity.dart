import 'package:flutter/material.dart';

class SettingEntity {
  final String? did;
  final String title;
  final String? routes;
  final String? titleKey;
  final IconData? icon;
  final IconData? icon2;
  final bool? hasCopy;
  final String? description;
  final String? dps;
  final String? descriptionKey;
  final bool? isSwitch;
  final String? labelIcon;
  final bool? child;
  final Color? color;
  final String? labelKey;
  final int? id; // 🆕 ID để map với description array
  bool switchValue;

  SettingEntity({
    required this.title,
    this.did,
    this.hasCopy,
    this.dps,
    this.labelIcon,
    this.descriptionKey,
    this.labelKey,
    this.routes,
    this.titleKey,
    this.id,
    this.icon,
    this.child = false,
    this.icon2,
    this.description,
    this.isSwitch = false,
    this.color,
    this.switchValue = false,
  });
}
