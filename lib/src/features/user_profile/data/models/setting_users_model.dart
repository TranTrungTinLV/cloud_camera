/// -------------------------------------------------------------------------
/// 📁 File: setting_users_model.dart
///
/// ✅ Mục đích:
/// Các model kế thừa từ SettingUserEntity để xác định từng loại cấu hình UI.
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/src/features/user_profile/domain/entities/setting_user.dart';

/// 👉 Model đại diện một mục cài đặt chung
class SettingUsersModel extends SettingUserEntity {
  SettingUsersModel({
    required super.titleKey,
    super.routes,
    super.img,
    super.isSwitch = false,
    super.label,
    super.imgNight,
  });
}

/// 👉 Model đại diện một mục chọn ngôn ngữ
class LanguaguesModel extends SettingUserEntity {
  LanguaguesModel({required super.titleKey, required super.img});
}

/// 👉 Model đại diện một chế độ giao diện (sáng/tối)
class DarkModeModel extends SettingUserEntity {
  DarkModeModel({required super.titleKey, super.img, super.isSwitch = false, super.label});
}
