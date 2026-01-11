import 'package:camera_app/src/features/user_profile/data/models/setting_users_model.dart';
import 'package:camera_app/src/features/user_profile/domain/entities/setting_user.dart';
import 'package:camera_app/src/routes/app_routes.dart';

// Tổng quan danh sách cài đặt
List<SettingUserEntity> overViewSettingItem = [
  // SettingUsersModel(titleKey: "my_order", img: 'assets/images/icons/setting/store.png', routes: '/my_order'),
  SettingUsersModel(titleKey: "setting", img: 'assets/images/icons/setting/setting.svg', routes: AppRoutes.settingUser),
  SettingUsersModel(
    titleKey: "support_service",
    img: 'assets/images/icons/setting/support.svg',
    routes: AppRoutes.support,
  ),
  SettingUsersModel(
    titleKey: "user_guide",
    img: 'assets/images/icons/setting/guide_user.svg',
    routes: AppRoutes.userGuide,
  ),
  SettingUsersModel(
    titleKey: "introduction",
    img: 'assets/images/icons/setting/introduction.svg',
    routes: AppRoutes.introduction,
  ),
  SettingUsersModel(
    titleKey: "privacy_policy",
    img: 'assets/images/icons/setting/privacy.svg',
    routes: AppRoutes.privacyPolicy,
  ),
];

/// 👉 Danh sách các mục cài đặt trong trang tài khoản
List<SettingUserEntity> settingUserItem = [
  SettingUsersModel(
    titleKey: 'account_and_security',
    routes: '/edit-user',
    img: 'assets/images/icons/setting/hugeicons_security-lock.png',
    imgNight: 'assets/images/icons/setting/hugeicons_security-lock-night.png',
  ), // Tài khoản và bảo mật

  SettingUsersModel(
    titleKey: 'dark_mode',
    routes: '/dark-mode',
    img: 'assets/images/icons/setting/akar-icons_moon.png',
    imgNight: 'assets/images/icons/setting/akar-icons_sun-night.png',
  ), //Ngoại Hình

  SettingUsersModel(
    titleKey: 'customize_for_homepage',
    routes: AppRoutes.customizePhone,
    img: 'assets/images/icons/setting/tabler_home-cog.png',
    imgNight: 'assets/images/icons/setting/tabler_home-cog-night.png',
  ), // Tùy Chỉnh Cho Trang Chủ

  SettingUsersModel(
    titleKey: 'language_settings',
    routes: '/language-settings',
    label: 'mobile_device_tracking',
    img: 'assets/images/icons/setting/group.png',
    imgNight: 'assets/images/icons/setting/group-night.png',
  ), //Ngôn Ngữ

  SettingUsersModel(
    titleKey: 'enable_message_alert',
    routes: '/play-on-mobile-network',
    isSwitch: true,
    label: 'enable_message_alert',
    img: 'assets/images/icons/setting/mynaui_chart-column-decreasing.png',
    imgNight: 'assets/images/icons/setting/mynaui_chart-column-decreasing-night.png',
  ), //Bật thông báo
  SettingUsersModel(titleKey: 'logout'),
];

/// 👉 Danh sách ngôn ngữ hiển thị (dùng cho chọn ngôn ngữ app)
List<SettingUserEntity> languaguesItem = [
  LanguaguesModel(titleKey: 'vi', img: 'assets/images/icons/vi.png'),
  LanguaguesModel(titleKey: 'en', img: 'assets/images/icons/en.png'),
  // LanguaguesModel(titleKey: 'zh', img: 'assets/images/icons/cn.png'),
];

/// 👉 Danh sách chế độ giao diện sáng/tối/hệ thống
List<SettingUserEntity> darkmodeItem = [
  DarkModeModel(titleKey: 'light', img: 'assets/images/dark_light_mode/lightMode.png', isSwitch: true),
  DarkModeModel(titleKey: 'dark', img: 'assets/images/dark_light_mode/darkMode.png', isSwitch: true),
  DarkModeModel(titleKey: 'system_mode', label: 'system_mode_desc', isSwitch: true),
];
