// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:equatable/equatable.dart';

/// Entity đại diện cho trạng thái pairing thiết bị
class DevicePairingEntity extends Equatable {
  final String deviceId;
  final String deviceName;
  final String ssid;
  final String password;
  final String token;
  final PairingStatus status;
  final String? errorMessage;
  final String? iconUrl;

  const DevicePairingEntity({
    required this.deviceId,
    required this.deviceName,
    required this.ssid,
    required this.password,
    required this.token,
    required this.status,
    this.errorMessage,
    this.iconUrl,
  });

  DevicePairingEntity copyWith({
    String? deviceId,
    String? deviceName,
    String? ssid,
    String? password,
    String? token,
    PairingStatus? status,
    String? errorMessage,
    String? iconUrl,
  }) {
    return DevicePairingEntity(
      deviceId: deviceId ?? this.deviceId,
      deviceName: deviceName ?? this.deviceName,
      ssid: ssid ?? this.ssid,
      password: password ?? this.password,
      token: token ?? this.token,
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      iconUrl: iconUrl ?? this.iconUrl,
    );
  }

  @override
  List<Object?> get props => [deviceId, deviceName, ssid, password, token, status, errorMessage, iconUrl];
}

/// Enum cho trạng thái pairing theo Tuya documentation
enum PairingStatus {
  initial, // Trạng thái ban đầu
  gettingToken, // Đang lấy token từ Tuya cloud
  tokenReady, // Token đã sẵn sàng, QR code được tạo
  waiting, // Đang chờ thiết bị quét QR
  scanned, // Thiết bị đã quét QR code thành công
  connecting, // Thiết bị đang kết nối WiFi
  connected, // Thiết bị đã kết nối WiFi thành công
  registering, // Đang đăng ký thiết bị với Tuya cloud
  deviceReady, // Thiết bị đã sẵn sàng và có thể sử dụng
  success, // Toàn bộ quá trình hoàn tất thành công
  failed, // Kết nối thất bại
  timeout, // Hết thời gian chờ
}
