class NotificationSettings {
  final bool isPushEnabled;
  final bool isDevicePushEnabled;
  final bool isFamilyPushEnabled;
  final bool isNoticePushEnabled;

  const NotificationSettings({
    required this.isPushEnabled,
    required this.isDevicePushEnabled,
    required this.isFamilyPushEnabled,
    required this.isNoticePushEnabled,
  });

  NotificationSettings copyWith({
    bool? isPushEnabled,
    bool? isDevicePushEnabled,
    bool? isFamilyPushEnabled,
    bool? isNoticePushEnabled,
  }) {
    return NotificationSettings(
      isPushEnabled: isPushEnabled ?? this.isPushEnabled,
      isDevicePushEnabled: isDevicePushEnabled ?? this.isDevicePushEnabled,
      isFamilyPushEnabled: isFamilyPushEnabled ?? this.isFamilyPushEnabled,
      isNoticePushEnabled: isNoticePushEnabled ?? this.isNoticePushEnabled,
    );
  }
}
