import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

// Lớp trừu tượng định nghĩa các phương thức cho nguồn dữ liệu phát hiện chuyển động
abstract class MotionDetectionDataSource {
  // Lấy cài đặt phát hiện chuyển động từ thiết bị
  Future<Map<String, dynamic>> getMotionDetectionSettings(String deviceId, String channelId);

  // Cập nhật cài đặt phát hiện chuyển động trên thiết bị
  Future<bool> updateMotionDetectionSettings(
    String deviceId,
    String channelId, {
    required bool enabled,
    required String sensitivity,
  });
}

// Triển khai lớp nguồn dữ liệu cho phát hiện chuyển động
class MotionDetectionDataSourceImpl implements MotionDetectionDataSource {
  // Tạo kênh giao tiếp với mã nguồn native
  static const MethodChannel _channel = MethodChannel('echo_p2p_client');

  @override
  Future<Map<String, dynamic>> getMotionDetectionSettings(String deviceId, String channelId) async {
    try {
      // Gọi phương thức native để lấy cài đặt phát hiện chuyển động
      final response = await _channel.invokeMethod('sendHTTP', {
        'deviceId': deviceId,
        'method': 'GET /Pictures/$channelId/Motion',
        'param': null,
      });

      if (response != null) {
        final responseString = response.toString();

        // Tìm phần XML trong response
        final int xmlIndex = responseString.indexOf('<?xml');
        if (xmlIndex >= 0) {
          // Phân tích cú pháp XML thành Map
          // Lưu ý: Đây là cách đơn giản hóa, trong thực tế cần sử dụng XML parser
          final Map<String, dynamic> result = {};

          // Kiểm tra giá trị Enable
          if (responseString.contains('<Enable>')) {
            final enableValue = responseString.contains('<Enable>true</Enable>');
            result['Enable'] = enableValue;
          }

          // Kiểm tra giá trị Senstive (độ nhạy)
          final sensitivePattern = RegExp(r'<Senstive>(.*?)</Senstive>');
          final sensitiveMatch = sensitivePattern.firstMatch(responseString);
          if (sensitiveMatch != null) {
            result['Senstive'] = sensitiveMatch.group(1);
          } else {
            result['Senstive'] = 'middle'; // Giá trị mặc định
          }

          return result;
        }

        // Nếu không tìm thấy XML, thử phân tích JSON
        try {
          return jsonDecode(response);
        } catch (e) {
          return {};
        }
      }

      return {};
    } catch (e) {
      debugPrint('Lỗi khi lấy cài đặt phát hiện chuyển động: $e');
      return {};
    }
  }

  @override
  Future<bool> updateMotionDetectionSettings(
    String deviceId,
    String channelId, {
    required bool enabled,
    required String sensitivity,
  }) async {
    try {
      // Chuẩn bị tham số XML cho cài đặt phát hiện chuyển động
      final String xmlParam = '''<?xml version="1.0" encoding="utf-8"?>
        <Motion>
          <Enable>$enabled</Enable>
          <Senstive>$sensitivity</Senstive>
        </Motion>''';

      // // Gọi phương thức native để cập nhật cài đặt
      // final response = await _channel.invokeMethod('sendHTTP', {
      //   'deviceId': deviceId,
      //   'method': 'PUT /Pictures/$channelId/Motion',
      //   'param': xmlParam,
      // });

      // // Kiểm tra kết quả trả về từ API
      // if (response != null) {
      //   final responseString = response.toString();
      //   // Xác nhận cập nhật thành công
      //   return responseString.contains('ResponseStatus') && !responseString.contains('Error');
      // }

      return true;
    } catch (e) {
      debugPrint('Lỗi khi cập nhật cài đặt phát hiện chuyển động: $e');
      return false;
    }
  }
}
