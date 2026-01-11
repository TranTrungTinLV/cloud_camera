// lib/src/features/videos/data/datasources/mock_video_control_datasource.dart
/// Mock DataSource cho điều khiển video
///
/// Sử dụng MethodChannel để giả lập giao tiếp với native code
/// Mỗi phương thức giả lập một tính năng điều khiển và trả về kết quả
library;

import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';

class MockVideoControlDataSource {
  final MethodChannel _channel = const MethodChannel('tuya_audio_talk_control');
  final Map<String, Map<String, dynamic>> _deviceStates = {};

  // Khởi tạo trạng thái mặc định cho thiết bị
  Future<Map<String, dynamic>> _getOrCreateDeviceState(String deviceId) async {
    if (!_deviceStates.containsKey(deviceId)) {
      _deviceStates[deviceId] = {
        'isStreamActive': false,
        'streamType': 0,
        'quality': 1,
        'isVoiceOn': false,
        'isTalkOn': false,
        'volumeLevel': 50,
        'ptzPresets': null,
        'currentPTZCommand': null,
        'isRecording': false,
        'recordingPath': null,
        'screenshotPath': null,
        'recordingSettings': null,
        'isPlaybackMode': false,
        'playbackFilePath': null,
      };
    }
    return _deviceStates[deviceId]!;
  }

  /// Bật/tắt âm thanh
  Future<Map<String, dynamic>> toggleVoice(String deviceId, bool enable) async {
    try {
      final muteValue = enable ? 0 : 1; // Tuya: 0 = unmute, 1 = mute

      await _channel.invokeMethod('toggleMute', {'devId': deviceId, 'mute': muteValue});

      final state = await _getOrCreateDeviceState(deviceId);
      state['isVoiceOn'] = enable;

      return {'success': true, 'isVoiceOn': enable};
    } on PlatformException catch (e) {
      throw Exception("Native mute/unmute failed: ${e.message}");
    }
  }

  /// Đặt chất lượng video
  Future<Map<String, dynamic>> setVideoQuality(String deviceId, int quality) async {
    try {
      final result = await _channel.invokeMethod('setVideoQuality', {'deviceId': deviceId, 'quality': quality});
      // Cập nhật trạng thái
      final deviceState = await _getOrCreateDeviceState(deviceId);
      deviceState['quality'] = result['currentQuality'];
      // Trả về kết quả thành công - Tuya SDK tự động áp dụng độ phân giải mới
      return {'success': true, 'quality': deviceState['quality'], 'message': 'Đã thay đổi độ phân giải thành công'};
    } on PlatformException catch (e) {
      throw Exception('Native setVideoQuality failed: ${e.message}');
    } catch (e) {
      throw Exception('Lỗi khi đặt chất lượng video: $e');
    }
  }

  Future<int> getVideoQuality(String deviceId) async {
    final result = await _channel.invokeMethod('getVideoClarity');
    final deviceState = await _getOrCreateDeviceState(deviceId);
    deviceState['quality'] = (result['currentQuality'] ?? 2) as int;
    debugPrint("Mock getVideoQuality: ${deviceState['quality']}");
    return deviceState['quality'];
  }

  /// Lấy danh sách các chất lượng video được hỗ trợ (2=SD, 4=HD, 8=UHD)
  Future<List<int>> getSupportedQualities(String deviceId) async {
    try {
      final result = await _channel.invokeMethod('getSupportedQualities', {'devId': deviceId});
      final supportedQualities = (result['supportedQualities'] as List?)?.cast<int>() ?? [2, 4];
      debugPrint("getSupportedQualities: $supportedQualities");
      return supportedQualities;
    } on PlatformException catch (e) {
      debugPrint('❌ Error getting supported qualities: ${e.message}');
      return [2, 4]; // Default to SD + HD if error
    }
  }

  /// Lấy bitrate hiện tại của video
  Future<double> getVideoBitRate(String deviceId) async {
    try {
      final result = await _channel.invokeMethod('getVideoBitRate', {'devId': deviceId});
      final bitRate = (result['bitRate'] ?? 0.0) as double;
      return bitRate;
    } on PlatformException catch (e) {
      debugPrint('❌ Error getting bitrate: ${e.message}');
      throw Exception('Native getVideoBitRate failed: ${e.message}');
    }
  }

  /// Chụp ảnh màn hình
  Future<Map<String, dynamic>> takeScreenshot(String deviceId, int channel, bool? isFavorite) async {
    try {
      // Gọi native Kotlin snapshot()
      final filePath = await _channel.invokeMethod<String>('takeScreenshot', {
        'devId': deviceId,
        'isFavorite': isFavorite ?? false,
      });

      // Cập nhật trạng thái
      final deviceState = await _getOrCreateDeviceState(deviceId);
      deviceState['screenshotPath'] = filePath;

      return {'success': true, 'screenshotPath': filePath};
    } on PlatformException catch (e) {
      throw Exception('Lỗi khi chụp ảnh màn hình: ${e.message}');
    }
  }

  /// Bật/tắt ghi hình
  Future<Map<String, dynamic>> toggleRecording(String deviceId, bool enable) async {
    debugPrint("vào stop Record");
    try {
      String? recordingPath;

      if (enable) {
        await _channel.invokeMethod('startRecording', {'devId': deviceId});
      } else {
        recordingPath = await _channel.invokeMethod<String>('stopRecording', {'devId': deviceId});
      }

      final deviceState = await _getOrCreateDeviceState(deviceId);
      deviceState['isRecording'] = enable;
      deviceState['recordingPath'] = recordingPath;

      return {'success': true, 'isRecording': enable, 'recordingPath': recordingPath};
    } on PlatformException catch (e) {
      throw Exception('Lỗi khi bật/tắt ghi hình: ${e.message}');
    }
  }

  /// Bật/tắt đàm thoại
  Future<Map<String, dynamic>> toggleTalk(String deviceId, bool enable) async {
    try {
      if (enable) {
        await _channel.invokeMethod('startAudioTalk', {'devId': deviceId});
      } else {
        await _channel.invokeMethod('stopAudioTalk', {'devId': deviceId});
      }

      final deviceState = await _getOrCreateDeviceState(deviceId);
      deviceState['isTalkOn'] = enable;

      return {'success': true, 'isTalkOn': enable};
    } catch (e) {
      throw Exception('Lỗi khi bật/tắt đàm thoại: $e');
    }
  }

  /// Lấy trạng thái hiện tại
  Future<Map<String, dynamic>> getCurrentState(String deviceId) async {
    return await _getOrCreateDeviceState(deviceId);
  }

  /// Giả lập gọi phương thức native
  Future<Map<String, dynamic>> _mockMethodCall(String method, Map<String, dynamic> arguments) async {
    // Giả lập độ trễ như gọi native thực tế
    await Future.delayed(const Duration(milliseconds: 200));

    switch (method) {
      case 'toggleVoice':
        final bool enable = arguments['enable'];
        return {'success': true, 'isVoiceOn': enable};

      case 'setVideoQuality':
        final int quality = arguments['quality'];
        // Đảm bảo quality trong khoảng hợp lệ [0, 3]
        final validQuality = quality.clamp(0, 3);
        return {'success': true, 'currentQuality': validQuality};

      case 'takeScreenshot':
        // Tạo ảnh mẫu dạng base64
        final String mockImageBase64 = await _generateMockImageBase64();
        return {'success': true, 'imageBase64': mockImageBase64};

      case 'toggleRecording':
        final bool enable = arguments['enable'];
        String? recordingPath;

        if (enable) {
          // Tạo đường dẫn giả lập cho video ghi
          final dir = await getTemporaryDirectory();
          recordingPath = '${dir.path}/recording_${DateTime.now().millisecondsSinceEpoch}.mp4';
        }

        return {'success': true, 'isRecording': enable, 'recordingPath': recordingPath};

      case 'toggleTalk':
        final bool enable = arguments['enable'];
        return {'success': true, 'isTalkOn': enable};

      default:
        throw Exception('Phương thức không được hỗ trợ: $method');
    }
  }

  /// Tạo ảnh mẫu dạng base64
  Future<String> _generateMockImageBase64() async {
    // Tạo ảnh demo đơn giản với màu ngẫu nhiên
    final int width = 320;
    final int height = 240;
    final byteData = Uint8List(width * height * 4); // RGBA image

    final random = Random();
    final r = random.nextInt(255);
    final g = random.nextInt(255);
    final b = random.nextInt(255);

    // Điền màu vào mỗi pixel
    for (var i = 0; i < width * height; i++) {
      byteData[i * 4] = r; // R
      byteData[i * 4 + 1] = g; // G
      byteData[i * 4 + 2] = b; // B
      byteData[i * 4 + 3] = 255; // A
    }

    // Convert to base64
    return base64Encode(byteData);
  }

  /// Lưu ảnh từ base64 ra file
  Future<String> _saveBase64Image(String base64Image) async {
    try {
      final Uint8List bytes = base64Decode(base64Image);
      final dir = await getTemporaryDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final filePath = '${dir.path}/screenshot_$timestamp.png';

      // Lưu file
      final File file = File(filePath);
      await file.writeAsBytes(bytes);

      return filePath;
    } catch (e) {
      throw Exception('Không thể lưu ảnh: $e');
    }
  }
}
