import 'package:camera_app/src/features/cam_private_mode/data/datasource/sleep_schedule_data_source.dart';
import 'package:camera_app/src/features/cam_private_mode/domain/entities/sleep_now.dart';
import 'package:camera_app/src/features/cam_private_mode/domain/entities/sleep_schedule_entity.dart';
import 'package:camera_app/src/features/cam_private_mode/domain/repositories/sleep_schedule_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SleepRemoteDataSourceImpl implements SleepRemoteDataSource {
  static const _channel = MethodChannel('com.p6sai/device');

  @override
  Future<void> scheduleSleep(String deviceId, int channel, TimeOfDay from, TimeOfDay to) async {
    await _channel.invokeMethod('scheduleSleep', {
      'deviceId': deviceId,
      'channel': channel,
      'fromHour': from.hour,
      'fromMinute': from.minute,
      'toHour': to.hour,
      'toMinute': to.minute,
    });
  }

  @override
  Future<void> saveCustomSleepSchedule(String deviceId, String start, String end, List<String> days) {
    final xml = '''
<Schedule>
  <Enable>true</Enable>
  <Period>
    <Start>$start</Start>
    <End>$end</End>
    <Days>
      ${days.map((d) => '<Day>$d</Day>').join('\n')}
    </Days>
  </Period>
</Schedule>
''';
    return sendSleepScheduleXml(deviceId, xml);
  }

  @override
  Future<void> sendSleepScheduleXml(String deviceId, String xml) async {
    final cmd = "PUT /System/Schedule\r\n\r\n$xml";
    debugPrint("📤 [MOCK CMD] $cmd");
    await Future.delayed(Duration(milliseconds: 300));
  }
}

class SleepRepositoryImpl implements SleepRepository {
  final SleepRemoteDataSource remote;
  // ✅ Updated: Use TuyaPrivateModeHandler channel for native iOS integration
  final MethodChannel _privateModeChannel = const MethodChannel('tuya_private_mode');

  SleepRepositoryImpl(this.remote);

  @override
  Future<void> applySleepSchedule(SleepScheduleEntity schedule) {
    return remote.scheduleSleep(schedule.deviceId, schedule.channel, schedule.from, schedule.to);
  }

  @override
  Future<void> sendSleepScheduleXml(String deviceId, String xml) {
    return remote.sendSleepScheduleXml(deviceId, xml);
  }

  @override
  Future<void> saveCustomSleepSchedule(String deviceId, String start, String end, List<String> days) {
    return remote.saveCustomSleepSchedule(deviceId, start, end, days);
  }

  /// ✅ Updated: Use native iOS implementation via TuyaPrivateModeHandler
  @override
  Future<PrivacyZone> checkSupport(String deviceId) async {
    try {
      final response = await _privateModeChannel.invokeMethod<Map<String, dynamic>>('checkPrivacySupport', {
        'deviceId': deviceId,
      });

      if (response != null && response['success'] == true) {
        final isSupported = response['isSupported'] as bool? ?? false;
        final isEnabled = response['isEnabled'] as bool? ?? false;
        return PrivacyZone(isSupported: isSupported, isEnabled: isEnabled);
      } else {
        // Fallback for unsupported devices
        return PrivacyZone(isSupported: false, isEnabled: false);
      }
    } catch (e) {
      debugPrint("❌ [SleepRepository] Error checking privacy support: $e");
      // Return default values on error
      return PrivacyZone(isSupported: false, isEnabled: false);
    }
  }

  /// ✅ Updated: Use native iOS implementation via TuyaPrivateModeHandler with DP 105
  @override
  Future<void> togglePrivacyZone(String deviceId, bool enable) async {
    try {
      final response = await _privateModeChannel.invokeMethod<Map<String, dynamic>>('setPrivateMode', {
        'deviceId': deviceId,
        'isPrivate': enable,
      });

      if (response != null && response['success'] == true) {
        debugPrint("✅ [SleepRepository] Privacy mode toggled successfully: $enable");
      } else {
        throw Exception("Failed to toggle private mode");
      }
    } catch (e) {
      debugPrint("❌ [SleepRepository] Error toggling privacy zone: $e");
      throw Exception("Không thể thay đổi chế độ riêng tư: $e");
    }
  }
}
