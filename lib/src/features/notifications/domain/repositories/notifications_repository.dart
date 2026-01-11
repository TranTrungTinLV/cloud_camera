import '../entities/notification_settings.dart';

abstract class NotificationsRepository {
  Future<bool> getPushStatus();
  Future<void> setPushStatus(bool enable);
  Future<bool> getDevicePushStatus();
  Future<void> setDevicePushStatus(bool enable);
  Future<bool> getFamilyPushStatus();
  Future<void> setFamilyPushStatus(bool enable);
  Future<bool> getNoticePushStatus();
  Future<void> setNoticePushStatus(bool enable);
  Future<NotificationSettings> getNotificationSettings();
}
