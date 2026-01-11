import 'package:camera_app/src/features/notifications/notifications.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Notifications Feature Tests', () {
    test('NotificationSettings should be created correctly', () {
      const settings = NotificationSettings(
        isPushEnabled: true,
        isDevicePushEnabled: false,
        isFamilyPushEnabled: true,
        isNoticePushEnabled: false,
      );

      expect(settings.isPushEnabled, true);
      expect(settings.isDevicePushEnabled, false);
      expect(settings.isFamilyPushEnabled, true);
      expect(settings.isNoticePushEnabled, false);
    });

    test('NotificationSettings should copyWith correctly', () {
      const originalSettings = NotificationSettings(
        isPushEnabled: true,
        isDevicePushEnabled: false,
        isFamilyPushEnabled: true,
        isNoticePushEnabled: false,
      );

      final newSettings = originalSettings.copyWith(isPushEnabled: false, isDevicePushEnabled: true);

      expect(newSettings.isPushEnabled, false);
      expect(newSettings.isDevicePushEnabled, true);
      expect(newSettings.isFamilyPushEnabled, true); // unchanged
      expect(newSettings.isNoticePushEnabled, false); // unchanged
    });

    test('NotificationSettingsModel should serialize correctly', () {
      const settings = NotificationSettingsModel(
        isPushEnabled: true,
        isDevicePushEnabled: false,
        isFamilyPushEnabled: true,
        isNoticePushEnabled: false,
      );

      final json = settings.toJson();
      expect(json['isPushEnabled'], true);
      expect(json['isDevicePushEnabled'], false);
      expect(json['isFamilyPushEnabled'], true);
      expect(json['isNoticePushEnabled'], false);

      final fromJson = NotificationSettingsModel.fromJson(json);
      expect(fromJson.isPushEnabled, settings.isPushEnabled);
      expect(fromJson.isDevicePushEnabled, settings.isDevicePushEnabled);
      expect(fromJson.isFamilyPushEnabled, settings.isFamilyPushEnabled);
      expect(fromJson.isNoticePushEnabled, settings.isNoticePushEnabled);
    });
  });
}
