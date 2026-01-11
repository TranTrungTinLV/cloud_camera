import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/notification_settings_model.dart';

abstract class NotificationsRemoteDataSource {
  Future<bool> getPushStatus();
  Future<void> setPushStatus(bool enable);
  Future<bool> getDevicePushStatus();
  Future<void> setDevicePushStatus(bool enable);
  Future<bool> getFamilyPushStatus();
  Future<void> setFamilyPushStatus(bool enable);
  Future<bool> getNoticePushStatus();
  Future<void> setNoticePushStatus(bool enable);
  Future<NotificationSettingsModel> getNotificationSettings();
}

class NotificationsRemoteDataSourceImpl implements NotificationsRemoteDataSource {
  static const MethodChannel _channel = MethodChannel('notifications_channel');

  @override
  Future<bool> getPushStatus() async {
    try {
      final bool result = await _channel.invokeMethod('getPushStatus');
      return result;
    } on PlatformException catch (e) {
      throw Exception('Failed to get push status: ${e.message}');
    }
  }

  @override
  Future<void> setPushStatus(bool enable) async {
    try {
      await _channel.invokeMethod('setPushStatus', {'enable': enable});
    } on PlatformException catch (e) {
      throw Exception('Failed to set push status: ${e.message}');
    }
  }

  @override
  Future<bool> getDevicePushStatus() async {
    try {
      final bool result = await _channel.invokeMethod('getDevicePushStatus');
      return result;
    } on PlatformException catch (e) {
      throw Exception('Failed to get device push status: ${e.message}');
    }
  }

  @override
  Future<void> setDevicePushStatus(bool enable) async {
    try {
      await _channel.invokeMethod('setDevicePushStatus', {'enable': enable});
    } on PlatformException catch (e) {
      throw Exception('Failed to set device push status: ${e.message}');
    }
  }

  @override
  Future<bool> getFamilyPushStatus() async {
    try {
      final bool result = await _channel.invokeMethod('getFamilyPushStatus');
      return result;
    } on PlatformException catch (e) {
      throw Exception('Failed to get family push status: ${e.message}');
    }
  }

  @override
  Future<void> setFamilyPushStatus(bool enable) async {
    debugPrint("Family");
    try {
      await _channel.invokeMethod('setFamilyPushStatus', {'enable': enable});
    } on PlatformException catch (e) {
      throw Exception('Failed to set family push status: ${e.message}');
    }
  }

  @override
  Future<bool> getNoticePushStatus() async {
    try {
      final bool result = await _channel.invokeMethod('getNoticePushStatus');
      return result;
    } on PlatformException catch (e) {
      throw Exception('Failed to get notice push status: ${e.message}');
    }
  }

  @override
  Future<void> setNoticePushStatus(bool enable) async {
    try {
      await _channel.invokeMethod('setNoticePushStatus', {'enable': enable});
    } on PlatformException catch (e) {
      throw Exception('Failed to set notice push status: ${e.message}');
    }
  }

  @override
  Future<NotificationSettingsModel> getNotificationSettings() async {
    try {
      final bool isPushEnabled = await getPushStatus();
      final bool isDevicePushEnabled = await getDevicePushStatus();
      final bool isFamilyPushEnabled = await getFamilyPushStatus();
      final bool isNoticePushEnabled = await getNoticePushStatus();

      return NotificationSettingsModel(
        isPushEnabled: isPushEnabled,
        isDevicePushEnabled: isDevicePushEnabled,
        isFamilyPushEnabled: isFamilyPushEnabled,
        isNoticePushEnabled: isNoticePushEnabled,
      );
    } on PlatformException catch (e) {
      throw Exception('Failed to get notification settings: ${e.message}');
    }
  }
}
