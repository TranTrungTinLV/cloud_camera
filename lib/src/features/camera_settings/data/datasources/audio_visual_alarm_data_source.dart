import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

// Định nghĩa các phương thức cho nguồn dữ liệu báo động âm quang
abstract class AudioVisualAlarmDataSource {
  // Lấy cài đặt báo động âm quang từ thiết bị
  Future<Map<String, dynamic>> getAudioVisualAlarmSettings(String deviceId);

  // Cập nhật cài đặt báo động âm quang trên thiết bị
  Future<bool> updateAudioVisualAlarmSettings(
    String deviceId, {
    required bool isAudioEnabled,
    required bool isFlashingEnabled,
    String? soundType,
  });
}

// Triển khai lớp nguồn dữ liệu cho báo động âm quang
class AudioVisualAlarmDataSourceImpl implements AudioVisualAlarmDataSource {
  // Tạo kênh giao tiếp với mã nguồn native
  static const MethodChannel _channel = MethodChannel('echo_p2p_client');

  @override
  Future<Map<String, dynamic>> getAudioVisualAlarmSettings(String deviceId) async {
    try {
      // Gọi API để lấy cài đặt báo động âm quang
      // final response = await _channel.invokeMethod('sendHTTP', {
      //   'deviceId': deviceId,
      //   'method': 'GET /Pictures/1/PeopleDetectV1',
      //   'param': null,
      // });

      // if (response != null) {
      //   final data = jsonDecode(response);

      //   // Trích xuất thông tin về báo động âm quang từ phản hồi
      //   final Map<String, dynamic> result = {
      //     'isAudioEnabled': false,
      //     'isFlashingEnabled': false,
      //     'soundType': 'default',
      //   };

      //   // Kiểm tra trạng thái báo động âm thanh trong response
      //   if (data.containsKey('Trigger') && data['Trigger'] != null) {
      //     final trigger = data['Trigger'];

      //     // Kiểm tra BeepAlert (báo động âm thanh)
      //     if (trigger.containsKey('BeepAlert') && trigger['BeepAlert'] != null) {
      //       result['isAudioEnabled'] = trigger['BeepAlert']['Enable'] ?? false;

      //       // Nếu có thông tin loại âm thanh
      //       if (trigger['BeepAlert'].containsKey('SoundType')) {
      //         result['soundType'] = trigger['BeepAlert']['SoundType'] ?? 'default';
      //       }
      //     }

      //     // Kiểm tra AlarmOut (đèn báo động)
      //     if (trigger.containsKey('AlarmOut') && trigger['AlarmOut'] != null) {
      //       result['isFlashingEnabled'] = trigger['AlarmOut']['Enable'] ?? false;
      //     }
      //   }

      //   return result;
      // }

      return {'isAudioEnabled': false, 'isFlashingEnabled': false, 'soundType': 'default'};
    } catch (e) {
      try {
        //   // Thử sử dụng API phiên bản cũ nếu phiên bản mới không khả dụng
        return {'isAudioEnabled': false, 'isFlashingEnabled': false, 'soundType': 'default'};
      } catch (e) {
        debugPrint('Lỗi khi lấy cài đặt báo động âm quang: $e');
        return {'isAudioEnabled': false, 'isFlashingEnabled': false, 'soundType': 'default'};
      }
    }
  }

  @override
  Future<bool> updateAudioVisualAlarmSettings(
    String deviceId, {
    required bool isAudioEnabled,
    required bool isFlashingEnabled,
    String? soundType,
  }) async {
    try {
      //   // Tạo dữ liệu JSON để cập nhật cài đặt
      //   final Map<String, dynamic> updateData = {
      //     "Trigger": {
      //       "BeepAlert": {"_Version": 1.0, "Enable": isAudioEnabled},
      //       "AlarmOut": {"_Version": 1.0, "Enable": isFlashingEnabled, "AlarmOutMask": 1},
      //     },
      //   };

      //   // Thêm SoundType nếu được cung cấp
      //   if (soundType != null) {
      //     updateData["Trigger"]["BeepAlert"]["SoundType"] = soundType;
      //   }

      //   // Gọi API để cập nhật cài đặt
      //   final response = await _channel.invokeMethod('sendHTTP', {
      //     'deviceId': deviceId,
      //     'method': 'PUT /Pictures/1/PeopleDetectV1',
      //     'param': jsonEncode(updateData),
      //   });

      return true;
    } catch (e) {
      debugPrint('Lỗi khi cập nhật cài đặt báo động âm quang: $e');
      return false;
    }
  }
}
