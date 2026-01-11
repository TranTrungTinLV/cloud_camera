import 'package:camera_app/src/features/camera_settings/data/models/device_time_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:xml/xml.dart' as xml;

abstract class DeviceTimeDataSource {
  /// Đồng bộ thời gian với thiết bị
  Future<bool> syncDeviceTime(DeviceTimeModel deviceTime);

  /// Lấy thời gian định dạng hiện tại
  String getCurrentFormattedTime();

  /// Lấy thông tin thời gian từ thiết bị
  Future<DeviceTimeModel?> getDeviceTime(String deviceId);

  /// Lấy thông tin múi giờ từ thiết bị
  Future<int?> getDeviceTimezone(String deviceId);

  /// Lấy thông tin DST từ thiết bị
  Future<bool?> getDeviceDST(String deviceId);

  /// Đồng bộ thời gian thiết bị với thời gian của điện thoại
  Future<bool> syncWithPhoneTime(String deviceId, bool isDST, int timezone);
}

class DeviceTimeDataSourceImpl implements DeviceTimeDataSource {
  static const MethodChannel _platform = MethodChannel('com.camera_app/device_time');

  @override
  Future<bool> syncDeviceTime(DeviceTimeModel deviceTime) async {
    try {
      if (deviceTime.deviceId == null || deviceTime.deviceId!.isEmpty) {
        throw Exception('Device ID is required');
      }

      final Map<String, dynamic> arguments = {
        'in_strDID': deviceTime.deviceId,
        'Method': 'PUT /System/Time',
        'param': deviceTime.toXmlString(),
      };

      final result = await _platform.invokeMethod('sendHTTP', arguments);

      // Kiểm tra kết quả từ native
      if (result != null && result is Map) {
        // Kiểm tra trạng thái thành công (statusCode = 0)
        return result['statusCode'] == '0';
      }

      return false;
    } catch (e) {
      debugPrint('Không thể đồng bộ thời gian thiết bị: $e');
      return false;
    }
  }

  @override
  Future<DeviceTimeModel?> getDeviceTime(String deviceId) async {
    try {
      if (deviceId.isEmpty) {
        throw Exception('Device ID is required');
      }

      final Map<String, dynamic> arguments = {'in_strDID': deviceId, 'Method': 'GET /System/Time', 'param': null};

      final result = await _platform.invokeMethod('sendHTTP', arguments);

      if (result != null && result is String) {
        // Phân tích kết quả XML
        final document = xml.XmlDocument.parse(result);
        final timeElement = document.findAllElements('Time').first;

        final dateTimeFormatElement = timeElement.findElements('DateTimeFormat').firstOrNull;
        final timeFormatElement = timeElement.findElements('TimeFormat').firstOrNull;
        final systemTimeElement = timeElement.findElements('SystemTime').firstOrNull;

        if (systemTimeElement != null) {
          final dateTimeFormat = dateTimeFormatElement?.innerText ?? 'YYYYMMDD T hhmmss +zz';
          final timeFormat = timeFormatElement?.innerText ?? '24hour';
          final systemTime = systemTimeElement.innerText;

          // Phân tích timezone từ systemTime
          // Định dạng: YYYYMMDD T hhmmss +zz
          int timezone = 0;
          if (systemTime.length > 17) {
            final tzSign = systemTime[17] == '+' ? 1 : -1;
            final tzValue = int.tryParse(systemTime.substring(18, 20)) ?? 0;
            timezone = tzSign * tzValue;
          }

          return DeviceTimeModel(
            dateTimeFormat: dateTimeFormat,
            timeFormat: timeFormat,
            systemTime: systemTime,
            dst: false, // Sẽ lấy sau thông qua getDeviceDST
            deviceId: deviceId,
            timezone: timezone,
          );
        }
      }

      return null;
    } catch (e) {
      debugPrint('Không thể lấy thời gian thiết bị: $e');
      return null;
    }
  }

  @override
  Future<int?> getDeviceTimezone(String deviceId) async {
    try {
      if (deviceId.isEmpty) {
        throw Exception('Device ID is required');
      }

      final Map<String, dynamic> arguments = {'in_strDID': deviceId, 'Method': 'GET /System/NTP', 'param': null};

      final result = await _platform.invokeMethod('sendHTTP', arguments);

      if (result != null && result is String) {
        // Phân tích kết quả XML
        final document = xml.XmlDocument.parse(result);
        final ntpElement = document.findAllElements('NTP').first;
        final timezoneElement = ntpElement.findElements('TimeZone').firstOrNull;

        if (timezoneElement != null) {
          final timezoneString = timezoneElement.innerText;
          // Phân tích timezone từ chuỗi "CST-09:00:00"
          if (timezoneString.length >= 4) {
            final tzSign = timezoneString[3] == '-' ? -1 : 1;
            final tzValue = int.tryParse(timezoneString.substring(4, 6)) ?? 0;
            return tzSign * tzValue;
          }
        }
      }

      return null;
    } catch (e) {
      debugPrint('Không thể lấy múi giờ thiết bị: $e');
      return null;
    }
  }

  @override
  Future<bool?> getDeviceDST(String deviceId) async {
    try {
      if (deviceId.isEmpty) {
        throw Exception('Device ID is required');
      }

      final Map<String, dynamic> arguments = {'in_strDID': deviceId, 'Method': 'GET /System/DST', 'param': null};

      final result = await _platform.invokeMethod('sendHTTP', arguments);

      if (result != null && result is String) {
        // Phân tích kết quả XML
        final document = xml.XmlDocument.parse(result);
        final dstElement = document.findAllElements('DST').first;
        final enableElement = dstElement.findElements('Enable').firstOrNull;

        if (enableElement != null) {
          return enableElement.innerText.toLowerCase() == 'true';
        }
      }

      return false;
    } catch (e) {
      debugPrint('Không thể lấy trạng thái DST của thiết bị: $e');
      return false;
    }
  }

  @override
  Future<bool> syncWithPhoneTime(String deviceId, bool isDST, int timezone) async {
    try {
      if (deviceId.isEmpty) {
        debugPrint("Device ID không được để trống");
        throw Exception('Device ID is required');
      }
      // Tạo model với thời gian hiện tại của điện thoại
      final deviceTime = DeviceTimeModel.withCurrentTime(dst: isDST, deviceId: deviceId, customTimezone: timezone);
      final result = await syncDeviceTime(deviceTime);
      debugPrint("Kết quả syncDeviceTime: $result");

      return result;
    } catch (e) {
      debugPrint('Không thể đồng bộ thời gian với điện thoại: $e');
      return false;
    }
  }

  @override
  String getCurrentFormattedTime() {
    final deviceTime = DeviceTimeModel.withCurrentTime();
    return deviceTime.systemTime;
  }
}
