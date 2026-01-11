/// -------------------------------------------------------------------------
/// 📁 qr_config_entity.dart
///
/// ✅ Mục đích:
/// Entity chứa thông tin cấu hình để tạo mã QR cho thiết bị.
/// Bao gồm thông tin WiFi, timezone, key và địa chỉ IP/port.
///
/// ✅ Cấu trúc QR:
/// S=ssid&P=pwd&T=timeString&K=key&A=ipAddress+ipPort
/// - ssid và pwd: Base64 encoded
/// - timeString: Chênh lệch múi giờ theo phút (ví dụ: +480)
/// - key: Chuỗi 5 ký tự tiếng Anh ngẫu nhiên
/// - ipAddress: Địa chỉ IP định dạng hex
/// - ipPort: Cổng trống ngẫu nhiên định dạng hex
/// -------------------------------------------------------------------------
library;

import 'package:equatable/equatable.dart';

class QrConfigEntity extends Equatable {
  /// Tên WiFi (sẽ được Base64 encoded)
  final String ssid;

  /// Mật khẩu WiFi (sẽ được Base64 encoded)
  final String password;

  /// Chênh lệch múi giờ theo phút (ví dụ: +480)
  final String timeString;

  /// Chuỗi 5 ký tự tiếng Anh ngẫu nhiên
  final String key;

  /// Địa chỉ IP của điện thoại (định dạng hex)
  final String ipAddress;

  /// Cổng trống ngẫu nhiên (định dạng hex)
  final String ipPort;

  const QrConfigEntity({
    required this.ssid,
    required this.password,
    required this.timeString,
    required this.key,
    required this.ipAddress,
    required this.ipPort,
  });

  /// Tạo nội dung QR theo format: S=ssid&P=pwd&T=timeString&K=key&A=ipAddress+ipPort
  String get qrContent {
    return 'S=$ssid&P=$password&T=$timeString&K=$key&A=$ipAddress$ipPort';
  }

  @override
  List<Object?> get props => [
        ssid,
        password,
        timeString,
        key,
        ipAddress,
        ipPort,
      ];

  @override
  String toString() {
    return 'QrConfigEntity(ssid: $ssid, password: $password, timeString: $timeString, key: $key, ipAddress: $ipAddress, ipPort: $ipPort)';
  }
}
