/// -------------------------------------------------------------------------
/// 📁 File: setting_user.dart
///
/// ✅ Mục đích:
/// Entity định nghĩa dữ liệu cho các mục trong phần "Cài đặt tài khoản".
///
/// ✅ Cấu trúc:
/// - `titleKey`: key cho localization.
/// - `routes`: điều hướng đến màn hình tương ứng.
/// - `img`: icon ảnh (nếu có).
/// - `icons`: icon dạng vector (nếu có).
/// -------------------------------------------------------------------------
library;

import 'package:flutter/widgets.dart';

class SettingUserEntity {
  final String titleKey;
  final String? routes;
  final String? imgNight;
  bool? isSwitch;
  final String? label;
  final String? img;
  final IconData? icons;
  SettingUserEntity({
    required this.titleKey,
    this.routes,
    this.imgNight,
    this.img,
    this.icons,
    this.isSwitch,
    this.label,
  });
}
