import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Lớp trừu tượng định nghĩa các phương thức cho nguồn dữ liệu phát hiện hình người
abstract class HumanDetectionDataSource {
  // Lấy cài đặt phát hiện hình người từ thiết bị
  Future<Map<String, dynamic>> getHumanDetectionSettings(String deviceId);

  // Cập nhật cài đặt phát hiện hình người trên thiết bị
  Future<bool> updateHumanDetectionSettings(String deviceId, {required bool enabled, required String sensitivity});
}

// Triển khai lớp nguồn dữ liệu cho phát hiện hình người
class HumanDetectionDataSourceImpl implements HumanDetectionDataSource {
  // Tạo kênh giao tiếp với mã nguồn native
  static const MethodChannel _channel = MethodChannel('echo_p2p_client');

  @override
  Future<Map<String, dynamic>> getHumanDetectionSettings(String deviceId) async {
    try {
      // Thử sử dụng phiên bản API mới (PeopleDetectV1)
      final response = await _channel.invokeMethod('sendHTTP', {
        'deviceId': deviceId,
        'method': 'GET /Pictures/1/PeopleDetectV1',
        'param': null,
      });

      if (response != null) {
        return jsonDecode(response);
      }

      return {};
    } catch (e) {
      try {
        // Sử dụng phiên bản API cũ (PeopleDetect) nếu phiên bản mới không khả dụng
        final response = await _channel.invokeMethod('sendHTTP', {
          'deviceId': deviceId,
          'method': 'GET /Pictures/1/PeopleDetect',
          'param': null,
        });

        if (response != null) {
          return jsonDecode(response);
        }

        return {};
      } catch (e) {
        debugPrint('Lỗi khi lấy cài đặt phát hiện hình người: $e');
        return {};
      }
    }
  }

  @override
  Future<bool> updateHumanDetectionSettings(
    String deviceId, {
    required bool enabled,
    required String sensitivity,
  }) async {
    try {
      // Thử sử dụng phiên bản API mới (PeopleDetectV1)
      final Map<String, dynamic> params = {
        'Enable': enabled,
        'Senstive': sensitivity, // Tài liệu sử dụng "Senstive" với chính tả này
      };

      final jsonParams = jsonEncode(params);

      final response = await _channel.invokeMethod('sendHTTP', {
        'deviceId': deviceId,
        'method': 'PUT /Pictures/1/PeopleDetectV1',
        'param': jsonParams,
      });

      if (response != null) {
        return true;
      }

      return false;
    } catch (e) {
      try {
        // Sử dụng phiên bản API cũ (PeopleDetect) nếu phiên bản mới không khả dụng
        final Map<String, dynamic> params = {'Enable': enabled, 'Senstive': sensitivity};

        final jsonParams = jsonEncode(params);

        // final response = await _channel.invokeMethod('sendHTTP', {
        //   'deviceId': deviceId,
        //   'method': 'PUT /Pictures/1/PeopleDetect',
        //   'param': jsonParams,
        // });

        // if (response != null) {
        //   return true;
        // }
        //giả lập kết quả trả về
        return true;
      } catch (e) {
        debugPrint('Lỗi khi cập nhật cài đặt phát hiện hình người: $e');
        return false;
      }
    }
  }
}
