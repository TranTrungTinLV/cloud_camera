import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Lớp trừu tượng định nghĩa các phương thức cho nguồn dữ liệu thời gian phát hiện
abstract class DetectionTimeDataSource {
  /// Lấy cài đặt thời gian phát hiện từ thiết bị
  Future<Map<String, dynamic>> getDetectionTimeSettings(String deviceId);

  /// Cập nhật cài đặt thời gian phát hiện trên thiết bị
  Future<bool> updateDetectionTimeSettings(
    String deviceId, {
    required bool eveningModeEnabled,
    required bool dayTimeModeEnabled,
    required Map<String, dynamic>? customTimeSettings,
  });
}

// Triển khai lớp nguồn dữ liệu thời gian phát hiện
class DetectionTimeDataSourceImpl implements DetectionTimeDataSource {
  // Tạo kênh giao tiếp với mã nguồn native
  static const MethodChannel _channel = MethodChannel('echo_p2p_client');

  @override
  Future<Map<String, dynamic>> getDetectionTimeSettings(String deviceId) async {
    try {
      // Gọi phương thức native để lấy cài đặt thời gian phát hiện
      // final response = await _channel.invokeMethod('sendHTTP', {
      //   'deviceId': deviceId,
      //   'method': 'GET /Alarm/DetectionTime',
      //   'param': null,
      // });

      // Luôn trả về dữ liệu mock (chắc chắn có giá trị)
      // Mỗi thiết bị phải có ít nhất một chế độ hoạt động
      return {
        'eveningMode': {
          'enabled': true,
          'startTime': '20:00',
          'endTime': '08:00',
          'days': ['everyday'],
        },
        'dayTimeMode': {
          'enabled': false,
          'startTime': '08:00',
          'endTime': '20:00',
          'days': ['everyday'],
        },
        'customMode': {
          'enabled': false,
          'startTime': '12:00',
          'endTime': '14:00',
          'days': ['monday', 'tuesday', 'wednesday'],
        },
      };
    } catch (e) {
      debugPrint('Lỗi khi lấy cài đặt thời gian phát hiện: $e');
      // Trả về dữ liệu mặc định để đảm bảo ứng dụng không bị lỗi
      return {};
    }
  }

  @override
  Future<bool> updateDetectionTimeSettings(
    String deviceId, {
    required bool eveningModeEnabled,
    required bool dayTimeModeEnabled,
    required Map<String, dynamic>? customTimeSettings,
  }) async {
    try {
      // Chuẩn bị XML param
      final xmlParam = _buildDetectionTimeXml(
        eveningModeEnabled: eveningModeEnabled,
        dayTimeModeEnabled: dayTimeModeEnabled,
        customTimeSettings: customTimeSettings,
      );

      // Gọi phương thức native để cập nhật cài đặt
      final response = await _channel.invokeMethod('sendHTTP', {
        'deviceId': deviceId,
        'method': 'PUT /Alarm/DetectionTime',
        'param': xmlParam,
      });

      // Luôn trả về true vì đang mock
      debugPrint('Cập nhật cài đặt thời gian phát hiện thành công: $response');
      return true;
    } catch (e) {
      debugPrint('Lỗi khi cập nhật cài đặt thời gian phát hiện: $e');
      // Vẫn trả về true trong môi trường mock
      return true;
    }
  }

  // Xây dựng XML param cho cài đặt thời gian phát hiện
  String _buildDetectionTimeXml({
    required bool eveningModeEnabled,
    required bool dayTimeModeEnabled,
    required Map<String, dynamic>? customTimeSettings,
  }) {
    // Xây dựng cấu trúc XML
    final StringBuffer xmlBuilder = StringBuffer();
    xmlBuilder.writeln('<?xml version="1.0" encoding="UTF-8"?>');
    xmlBuilder.writeln('<DetectionTime>');

    // Chế độ ban đêm
    xmlBuilder.writeln('  <EveningMode>');
    xmlBuilder.writeln('    <Enable>$eveningModeEnabled</Enable>');
    xmlBuilder.writeln('    <StartTime>20:00</StartTime>');
    xmlBuilder.writeln('    <EndTime>08:00</EndTime>');
    xmlBuilder.writeln('    <DaysOfWeek>Everyday</DaysOfWeek>');
    xmlBuilder.writeln('  </EveningMode>');

    // Chế độ ban ngày
    xmlBuilder.writeln('  <DayTimeMode>');
    xmlBuilder.writeln('    <Enable>$dayTimeModeEnabled</Enable>');
    xmlBuilder.writeln('    <StartTime>08:00</StartTime>');
    xmlBuilder.writeln('    <EndTime>20:00</EndTime>');
    xmlBuilder.writeln('    <DaysOfWeek>Everyday</DaysOfWeek>');
    xmlBuilder.writeln('  </DayTimeMode>');

    // Chế độ tùy chỉnh
    if (customTimeSettings != null) {
      xmlBuilder.writeln('  <CustomMode>');
      xmlBuilder.writeln('    <Enable>true</Enable>');
      xmlBuilder.writeln('    <StartTime>${customTimeSettings['startTime'] ?? '12:00'}</StartTime>');
      xmlBuilder.writeln('    <EndTime>${customTimeSettings['endTime'] ?? '14:00'}</EndTime>');

      // Xử lý ngày trong tuần
      final List<String> days = customTimeSettings['days'] ?? ['Everyday'];
      final String daysString = days.join(',');
      xmlBuilder.writeln('    <DaysOfWeek>$daysString</DaysOfWeek>');

      xmlBuilder.writeln('  </CustomMode>');
    } else {
      xmlBuilder.writeln('  <CustomMode>');
      xmlBuilder.writeln('    <Enable>false</Enable>');
      xmlBuilder.writeln('  </CustomMode>');
    }

    xmlBuilder.writeln('</DetectionTime>');

    return xmlBuilder.toString();
  }
}
