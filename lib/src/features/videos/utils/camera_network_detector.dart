/// -------------------------------------------------------------------------
/// 📁 File: camera_network_detector.dart
///
/// ✅ Mục đích:
/// Helper class để phát hiện loại mạng của camera (4G hoặc WiFi)
///
/// ✅ Chức năng:
/// - Phát hiện camera 4G dựa vào WiFi signal strength
/// - Phát hiện camera 4G dựa vào device category/categoryCode
///
/// ⚠️ Lưu ý:
/// - Camera 4G thường không có WiFi signal hoặc WiFi signal rất yếu
/// - Một số camera 4G có category code đặc biệt
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/src/features/camera_settings/domain/entities/wifi_signal_result.dart';
import 'package:camera_app/src/features/tuya_camera/domain/entities/tuya_camera_entity.dart';
import 'package:flutter/foundation.dart';

class CameraNetworkDetector {
  /// Phát hiện camera có phải là 4G không
  ///
  /// Các tiêu chí để xác định camera 4G:
  /// 1. WiFi signal strength là null hoặc không có
  /// 2. Category code chứa "4g" hoặc "nb-iot"
  /// 3. Category là "sp" (smart camera with SIM)
  ///
  /// Returns:
  /// - `true` nếu là camera 4G
  /// - `false` nếu là camera WiFi
  /// - `null` nếu không thể xác định
  static bool? is4GCamera({required TuyaCameraEntity device, WifiSignalResult? wifiSignalResult}) {
    // Tiêu chí 1: Kiểm tra WiFi signal
    // Nếu không có WiFi signal hoặc WiFi signal strength error -> có thể là 4G
    final hasNoWifi =
        wifiSignalResult == null || wifiSignalResult.success == false || wifiSignalResult.signalStrength == null;

    // Tiêu chí 2: Kiểm tra category code
    final categoryCodeLower = (device.categoryCode ?? '').toLowerCase();
    final categoryLower = (device.category ?? '').toLowerCase();

    final has4GInCategory =
        categoryCodeLower.contains('4g') ||
        categoryCodeLower.contains('nb-iot') ||
        categoryCodeLower.contains('nbiot') ||
        categoryLower.contains('4g') ||
        categoryLower == 'sp' || // Smart camera with SIM
        categoryCodeLower == 'dghsxj'; // Camera 4G code từ Tuya

    // Tiêu chí 3: Kiểm tra device IP (camera 4G thường không có local IP hoặc IP là IP public)
    // Camera WiFi thường có IP local (192.168.x.x, 10.x.x.x)
    final ip = device.ip ?? '';
    final hasLocalIP = ip.startsWith('192.168.') || ip.startsWith('10.') || ip.startsWith('172.');

    // Logic kết hợp:
    // - Nếu có category chứa 4G/nb-iot -> chắc chắn là 4G
    if (has4GInCategory) {
      return true;
    }

    // - Nếu không có WiFi và không có local IP -> nhiều khả năng là 4G
    if (hasNoWifi && !hasLocalIP) {
      return true;
    }

    // - Nếu có WiFi signal tốt và có local IP -> chắc chắn là WiFi
    if (!hasNoWifi && hasLocalIP) {
      return false;
    }

    // - Trường hợp còn lại không thể xác định chính xác
    return null;
  }

  /// Lấy timeout phù hợp cho loại camera
  ///
  /// Returns:
  /// - 15000ms (15 giây) cho camera 4G - tăng lên để đảm bảo kết nối ổn định
  /// - 8000ms (8 giây) cho camera WiFi
  /// - 10000ms (10 giây) nếu không xác định được
  static Duration getStreamTimeout({required TuyaCameraEntity device, WifiSignalResult? wifiSignalResult}) {
    final is4G = is4GCamera(device: device, wifiSignalResult: wifiSignalResult);

    if (is4G == true) {
      return const Duration(milliseconds: 15000); // 15 giây cho 4G - đủ cho delay + connection time
    } else if (is4G == false) {
      return const Duration(milliseconds: 8000); // 8 giây cho WiFi
    } else {
      return const Duration(milliseconds: 10000); // 10 giây nếu không chắc chắn
    }
  }

  /// Log thông tin mạng của camera để debug
  static void logCameraNetworkInfo({required TuyaCameraEntity device, WifiSignalResult? wifiSignalResult}) {
    final is4G = is4GCamera(device: device, wifiSignalResult: wifiSignalResult);
    final timeout = getStreamTimeout(device: device, wifiSignalResult: wifiSignalResult);

    debugPrint('📡 Camera Network Detection:');
    debugPrint('   Device ID: ${device.devId}');
    debugPrint('   Category: ${device.category}');
    debugPrint('   Category Code: ${device.categoryCode}');
    debugPrint('   IP: ${device.ip}');
    debugPrint('   WiFi Signal: ${wifiSignalResult?.signalStrength ?? "N/A"}');
    debugPrint('   SSID: ${wifiSignalResult?.ssid ?? "N/A"}');
    debugPrint(
      '   Is 4G: ${is4G == true
          ? "Yes"
          : is4G == false
          ? "No"
          : "Unknown"}',
    );
    debugPrint('   Stream Timeout: ${timeout.inMilliseconds}ms');
  }
}
