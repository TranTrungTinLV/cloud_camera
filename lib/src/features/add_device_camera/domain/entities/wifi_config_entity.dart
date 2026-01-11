// -------------------------------------------------------------------------
// 📁 wifi_config_entity.dart
//
// ✅ Mục đích:
// Entity định nghĩa cấu trúc dữ liệu WiFi configuration cho thiết bị camera.
// Chứa thông tin cần thiết để kết nối WiFi và gửi dữ liệu UDP theo document.
//
// ✅ Thuộc tính:
// - ssid: Tên mạng WiFi
// - password: Mật khẩu WiFi
// - deviceId: ID thiết bị camera
// - targetIP: IP đích (255.255.255.255)
// - destPort: Cổng đích (5555)
// - receivePort: Cổng nhận (5556)
// - shakeData: Dữ liệu SHAKE_DATA theo protocol
// -------------------------------------------------------------------------

class WiFiConfigEntity {
  final String ssid;
  final String password;
  final String deviceId;
  final String targetIP;
  final int destPort;
  final int receivePort;
  final List<int> shakeData;

  const WiFiConfigEntity({
    required this.ssid,
    required this.password,
    required this.deviceId,
    this.targetIP = '255.255.255.255',
    this.destPort = 5555,
    this.receivePort = 5556,
    this.shakeData = const [0x00, 0x00, 0x02, 0x5B],
  });

  @override
  String toString() {
    return 'WiFiConfigEntity(ssid: $ssid, deviceId: $deviceId, targetIP: $targetIP, destPort: $destPort, receivePort: $receivePort)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WiFiConfigEntity &&
        other.ssid == ssid &&
        other.password == password &&
        other.deviceId == deviceId &&
        other.targetIP == targetIP &&
        other.destPort == destPort &&
        other.receivePort == receivePort;
  }

  @override
  int get hashCode {
    return ssid.hashCode ^
        password.hashCode ^
        deviceId.hashCode ^
        targetIP.hashCode ^
        destPort.hashCode ^
        receivePort.hashCode;
  }
}
