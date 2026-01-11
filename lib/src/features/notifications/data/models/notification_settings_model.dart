import '../../domain/entities/notification_settings.dart';

class NotificationSettingsModel extends NotificationSettings {
  const NotificationSettingsModel({
    required super.isPushEnabled,
    required super.isDevicePushEnabled,
    required super.isFamilyPushEnabled,
    required super.isNoticePushEnabled,
  });

  factory NotificationSettingsModel.fromJson(Map<String, dynamic> json) {
    return NotificationSettingsModel(
      isPushEnabled: json['isPushEnabled'] ?? false,
      isDevicePushEnabled: json['isDevicePushEnabled'] ?? false,
      isFamilyPushEnabled: json['isFamilyPushEnabled'] ?? false,
      isNoticePushEnabled: json['isNoticePushEnabled'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'isPushEnabled': isPushEnabled,
      'isDevicePushEnabled': isDevicePushEnabled,
      'isFamilyPushEnabled': isFamilyPushEnabled,
      'isNoticePushEnabled': isNoticePushEnabled,
    };
  }
}
