/// -------------------------------------------------------------------------
/// 📁 udp_response_model.dart
///
/// ✅ Mục đích:
/// Model implementation của UdpResponseEntity cho data layer.
/// Parse dữ liệu UDP response theo document.
///
/// ✅ Chức năng:
/// - fromResponseData: Parse raw UDP response data
/// - extractSessionId: Trích xuất sessionId từ byte 462-467
/// - extractDeviceId: Trích xuất deviceId từ byte 138-157
/// -------------------------------------------------------------------------
library;

import 'dart:convert';
import 'package:camera_app/src/features/add_device_camera/domain/entities/udp_response_entity.dart';

class UdpResponseModel extends UdpResponseEntity {
  const UdpResponseModel({
    required super.sessionId,
    required super.deviceId,
    required super.did,
    required super.deviceName,
    required super.ipAddress,
    required super.port,
    required super.timestamp,
    required super.isSuccess,
    required super.message,
  });

  /// Factory constructor từ entity
  factory UdpResponseModel.fromEntity(UdpResponseEntity entity) {
    return UdpResponseModel(
      sessionId: entity.sessionId,
      deviceId: entity.deviceId,
      did: entity.did,
      deviceName: entity.deviceName,
      ipAddress: entity.ipAddress,
      port: entity.port,
      timestamp: entity.timestamp,
      isSuccess: entity.isSuccess,
      message: entity.message,
    );
  }

  /// Convert thành entity
  UdpResponseEntity toEntity() {
    return UdpResponseEntity(
      sessionId: sessionId,
      deviceId: deviceId,
      did: did,
      deviceName: deviceName,
      ipAddress: ipAddress,
      port: port,
      timestamp: timestamp,
      isSuccess: isSuccess,
      message: message,
    );
  }

  /// Parse từ raw UDP response data theo document
  factory UdpResponseModel.fromResponseData(List<int> data) {
    try {
      // Kiểm tra độ dài data
      if (data.length < 467) {
        return UdpResponseModel(
          sessionId: '',
          deviceId: '',
          did: '',
          deviceName: 'Unknown Device',
          ipAddress: '192.168.1.1',
          port: 8080,
          timestamp: DateTime.now(),
          isSuccess: false,
          message: 'Dữ liệu response không đủ độ dài',
        );
      }

      // Trích xuất sessionId từ byte 462-467 (5 bytes)
      final sessionIdBytes = data.sublist(462, 467);
      final sessionId = utf8.decode(sessionIdBytes, allowMalformed: true);

      // Trích xuất deviceId từ byte 138-170 (32 bytes), lấy 19 bytes đầu
      final deviceIdBytes = data.sublist(138, 157); // 19 bytes
      final deviceId = utf8.decode(deviceIdBytes, allowMalformed: true);

      return UdpResponseModel(
        sessionId: sessionId.trim(),
        deviceId: deviceId.trim(),
        did: deviceId.trim(),
        deviceName: 'Camera Device',
        ipAddress: '192.168.1.150',
        port: 8080,
        timestamp: DateTime.now(),
        isSuccess: true,
        message: 'Nhận response thành công',
      );
    } catch (e) {
      return UdpResponseModel(
        sessionId: '',
        deviceId: '',
        did: '',
        deviceName: 'Unknown Device',
        ipAddress: '192.168.1.1',
        port: 8080,
        timestamp: DateTime.now(),
        isSuccess: false,
        message: 'Lỗi parse response: ${e.toString()}',
      );
    }
  }

  /// Factory constructor từ Map
  factory UdpResponseModel.fromMap(Map<String, dynamic> map) {
    return UdpResponseModel(
      sessionId: map['sessionId'] ?? '',
      deviceId: map['deviceId'] ?? '',
      did: map['did'] ?? map['deviceId'] ?? '',
      deviceName: map['deviceName'] ?? 'Unknown Device',
      ipAddress: map['ipAddress'] ?? '192.168.1.1',
      port: map['port'] ?? 8080,
      timestamp: DateTime.tryParse(map['timestamp'] ?? '') ?? DateTime.now(),
      isSuccess: map['isSuccess'] ?? false,
      message: map['message'] ?? '',
    );
  }

  /// Convert thành Map
  Map<String, dynamic> toMap() {
    return {
      'sessionId': sessionId,
      'deviceId': deviceId,
      'did': did,
      'deviceName': deviceName,
      'ipAddress': ipAddress,
      'port': port,
      'timestamp': timestamp.toIso8601String(),
      'isSuccess': isSuccess,
      'message': message,
    };
  }
}
