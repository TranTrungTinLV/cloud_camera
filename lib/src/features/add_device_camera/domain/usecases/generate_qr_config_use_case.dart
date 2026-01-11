/// -------------------------------------------------------------------------
/// 📁 generate_qr_config_use_case.dart
///
/// ✅ Mục đích:
/// Use case để tạo cấu hình QR code cho thiết bị.
/// Bao gồm: mã hóa Base64 cho SSID/password, tính toán timezone offset,
/// chuyển đổi IP/port sang hex, và tạo key ngẫu nhiên.
/// -------------------------------------------------------------------------
library;

import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../entities/qr_config_entity.dart';

class GenerateQrConfigUseCase {
  /// Tạo cấu hình QR từ thông tin WiFi
  ///
  /// [ssid] - Tên WiFi
  /// [password] - Mật khẩu WiFi
  /// [deviceIpAddress] - Địa chỉ IP của thiết bị (tùy chọn, sẽ tự động lấy nếu null)
  /// [devicePort] - Cổng của thiết bị (tùy chọn, sẽ tự động tạo nếu null)
  Future<QrConfigEntity> call({
    required String ssid,
    required String password,
    String? deviceIpAddress,
    int? devicePort,
  }) async {
    try {
      // 1. Mã hóa SSID và password bằng Base64
      final encodedSsid = _encodeToBase64(ssid);
      final encodedPassword = _encodeToBase64(password);

      debugPrint('📱 [QR Config] SSID gốc: $ssid -> Base64: $encodedSsid');
      debugPrint('📱 [QR Config] Password gốc: $password -> Base64: $encodedPassword');

      // 2. Tính toán timezone offset
      final timeString = _calculateTimezoneOffset();
      debugPrint('📱 [QR Config] Timezone offset: $timeString');

      // 3. Tạo key ngẫu nhiên 5 ký tự
      final key = _generateRandomKey();
      debugPrint('📱 [QR Config] Random key: $key');

      // 4. Lấy địa chỉ IP của thiết bị hiện tại
      final ipAddress = deviceIpAddress ?? await _getDeviceIpAddress();
      final hexIpAddress = _convertIpToHex(ipAddress);
      debugPrint('📱 [QR Config] IP Address: $ipAddress -> Hex: $hexIpAddress');

      // 5. Tạo cổng ngẫu nhiên và chuyển sang hex
      final port = devicePort ?? _generateRandomPort();
      final hexPort = _convertPortToHex(port);
      debugPrint('📱 [QR Config] Port: $port -> Hex: $hexPort');

      final config = QrConfigEntity(
        ssid: encodedSsid,
        password: encodedPassword,
        timeString: timeString,
        key: key,
        ipAddress: hexIpAddress,
        ipPort: hexPort,
      );

      debugPrint('📱 [QR Config] QR Content: ${config.qrContent}');

      return config;
    } catch (e) {
      debugPrint('❌ [QR Config] Lỗi khi tạo cấu hình QR: $e');
      rethrow;
    }
  }

  /// Mã hóa chuỗi sang Base64
  String _encodeToBase64(String input) {
    final bytes = utf8.encode(input);
    return base64.encode(bytes);
  }

  /// Tính toán timezone offset theo phút
  String _calculateTimezoneOffset() {
    final now = DateTime.now();
    final utcNow = now.toUtc();
    final offsetInMinutes = now.difference(utcNow).inMinutes;

    final sign = offsetInMinutes >= 0 ? '+' : '-';
    final absoluteOffset = offsetInMinutes.abs();

    return '$sign$absoluteOffset';
  }

  /// Tạo key ngẫu nhiên 5 ký tự tiếng Anh
  String _generateRandomKey() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz';
    final random = Random();
    return String.fromCharCodes(
      Iterable.generate(5, (_) => chars.codeUnitAt(random.nextInt(chars.length))),
    );
  }

  /// Lấy địa chỉ IP của thiết bị hiện tại
  Future<String> _getDeviceIpAddress() async {
    try {
      // Thử kết nối đến một địa chỉ bên ngoài để lấy IP local
      final socket = await Socket.connect('8.8.8.8', 80);
      final ip = socket.address.address;
      await socket.close();
      return ip;
    } catch (e) {
      debugPrint('⚠️ [QR Config] Không thể lấy IP thực, sử dụng IP mặc định: $e');
      // Trả về IP mặc định nếu không lấy được
      return '192.168.1.100';
    }
  }

  /// Chuyển đổi địa chỉ IP sang định dạng hex
  String _convertIpToHex(String ipAddress) {
    final parts = ipAddress.split('.');
    if (parts.length != 4) {
      throw ArgumentError('Địa chỉ IP không hợp lệ: $ipAddress');
    }

    final hexParts = parts.map((part) {
      final intValue = int.parse(part);
      if (intValue < 0 || intValue > 255) {
        throw ArgumentError('Phần IP không hợp lệ: $part');
      }
      return intValue.toRadixString(16).padLeft(2, '0');
    }).toList();

    return hexParts.join('').toUpperCase();
  }

  /// Tạo cổng ngẫu nhiên
  int _generateRandomPort() {
    final random = Random();
    // Tạo cổng trong khoảng 8000-65535
    return 8000 + random.nextInt(57536);
  }

  /// Chuyển đổi cổng sang định dạng hex
  String _convertPortToHex(int port) {
    if (port < 0 || port > 65535) {
      throw ArgumentError('Cổng không hợp lệ: $port');
    }
    return port.toRadixString(16).padLeft(4, '0').toUpperCase();
  }
}
