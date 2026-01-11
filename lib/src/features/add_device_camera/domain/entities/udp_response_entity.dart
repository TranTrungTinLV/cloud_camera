/// -------------------------------------------------------------------------
/// 📁 udp_response_entity.dart
///
/// ✅ Mục đích:
/// Entity định nghĩa cấu trúc dữ liệu response từ thiết bị qua UDP.
/// Chứa thông tin thiết bị và session được trích xuất từ response data.
///
/// ✅ Thuộc tính:
/// - sessionId: Session ID từ byte 462-467
/// - deviceId: Device ID từ byte 138-157 (alias cho did)
/// - did: Device ID (tương tự deviceId)
/// - deviceName: Tên thiết bị
/// - ipAddress: Địa chỉ IP của thiết bị
/// - port: Cổng kết nối của thiết bị
/// - timestamp: Thời gian phản hồi
/// - isSuccess: Trạng thái thành công/thất bại
/// - message: Thông báo kết quả
/// -------------------------------------------------------------------------
library;

class UdpResponseEntity {
  final String sessionId;
  final String deviceId;
  final String did; // Device ID (alias for deviceId)
  final String deviceName;
  final String ipAddress;
  final int port;
  final DateTime timestamp;
  final bool isSuccess;
  final String message;

  const UdpResponseEntity({
    required this.sessionId,
    required this.deviceId,
    required this.did,
    required this.deviceName,
    required this.ipAddress,
    required this.port,
    required this.timestamp,
    required this.isSuccess,
    required this.message,
  });

  @override
  String toString() {
    return 'UdpResponseEntity(sessionId: $sessionId, deviceId: $deviceId, did: $did, deviceName: $deviceName, ipAddress: $ipAddress, port: $port, timestamp: $timestamp, isSuccess: $isSuccess, message: $message)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UdpResponseEntity &&
        other.sessionId == sessionId &&
        other.deviceId == deviceId &&
        other.did == did &&
        other.deviceName == deviceName &&
        other.ipAddress == ipAddress &&
        other.port == port &&
        other.timestamp == timestamp &&
        other.isSuccess == isSuccess &&
        other.message == message;
  }

  @override
  int get hashCode {
    return sessionId.hashCode ^
           deviceId.hashCode ^
           did.hashCode ^
           deviceName.hashCode ^
           ipAddress.hashCode ^
           port.hashCode ^
           timestamp.hashCode ^
           isSuccess.hashCode ^
           message.hashCode;
  }
}
