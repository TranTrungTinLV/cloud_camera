import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class DetectionZoneDataSource {
  // Lấy cấu hình khu vực phát hiện từ thiết bị
  Future<Map<String, dynamic>> getDetectionZoneConfig(String deviceId, String channelId);

  // Cập nhật cấu hình khu vực phát hiện lên thiết bị
  Future<bool> updateDetectionZoneConfig(String deviceId, String channelId, Map<String, dynamic> config);
}

// Triển khai lớp nguồn dữ liệu cho khu vực phát hiện
class DetectionZoneDataSourceImpl implements DetectionZoneDataSource {
  // Kênh giao tiếp với mã nguồn native
  static const MethodChannel _channel = MethodChannel('echo_p2p_client');

  // Khóa lưu trữ trong Shared Preferences để giả lập API
  static const String _prefKey = 'mock_detection_zone_config';

  // Dữ liệu mẫu cho trường hợp chưa có dữ liệu
  final Map<String, dynamic> _defaultConfig = {
    "PeopleDetectRegionList": {
      "_Version": 1.0,
      "Region": {"ID": 1, "TopLeftX": 0, "TopLeftY": 0, "BottomRightX": 703, "BottomRightY": 575},
    },
    "_Version": 1.0,
    "__name": "PeopleDetect",
    "Enable": true,
    "Senstive": "middle",
  };

  @override
  Future<Map<String, dynamic>> getDetectionZoneConfig(String deviceId, String channelId) async {
    try {
      // Trong môi trường thực tế, chúng ta sẽ gọi API thực
      // final response = await _channel.invokeMethod('sendHTTP', {
      //   'deviceId': deviceId,
      //   'method': 'GET /Pictures/$channelId/PeopleDetectV1',
      //   'param': null,
      // });

      // Mock dữ liệu bằng cách đọc từ SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final key = '${_prefKey}_${deviceId}_$channelId';

      // Nếu có dữ liệu đã lưu, trả về dữ liệu đó
      if (prefs.containsKey(key)) {
        final jsonString = prefs.getString(key);
        if (jsonString != null && jsonString.isNotEmpty) {
          return jsonDecode(jsonString);
        }
      }

      // Trả về dữ liệu mặc định nếu không có dữ liệu
      return _defaultConfig;
    } catch (e) {
      debugPrint('Lỗi khi lấy cấu hình khu vực phát hiện: $e');
      return _defaultConfig;
    }
  }

  @override
  Future<bool> updateDetectionZoneConfig(String deviceId, String channelId, Map<String, dynamic> config) async {
    try {
      // Trong môi trường thực tế, chúng ta sẽ gọi API thực
      // final response = await _channel.invokeMethod('sendHTTP', {
      //   'deviceId': deviceId,
      //   'method': 'PUT /Pictures/$channelId/PeopleDetectV1',
      //   'param': jsonEncode(config),
      // });

      // Mock dữ liệu bằng cách lưu vào SharedPreferences
      // final prefs = await SharedPreferences.getInstance();
      // final key = '${_prefKey}_${deviceId}_$channelId';

      // // Lưu dữ liệu dưới dạng chuỗi JSON
      // await prefs.setString(key, jsonEncode(config));

      // // Trả về kết quả thành công
      return true;
    } catch (e) {
      debugPrint('Lỗi khi cập nhật cấu hình khu vực phát hiện: $e');
      return false;
    }
  }
}
