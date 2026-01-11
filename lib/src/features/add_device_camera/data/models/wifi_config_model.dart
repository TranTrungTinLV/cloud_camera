/// -------------------------------------------------------------------------
/// 📁 wifi_config_model.dart
///
/// ✅ Mục đích:
/// Model implementation của WiFiConfigEntity cho data layer.
/// Chứa các method để convert từ/sang Map, JSON.
///
/// ✅ Chức năng:
/// - fromEntity: Tạo model từ entity
/// - toEntity: Convert model thành entity
/// - fromMap/toMap: Serialize/deserialize
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/src/features/add_device_camera/domain/entities/wifi_config_entity.dart';

class WiFiConfigModel extends WiFiConfigEntity {
  const WiFiConfigModel({
    required super.ssid,
    required super.password,
    required super.deviceId,
    super.targetIP,
    super.destPort,
    super.receivePort,
    super.shakeData,
  });

  /// Factory constructor từ entity
  factory WiFiConfigModel.fromEntity(WiFiConfigEntity entity) {
    return WiFiConfigModel(
      ssid: entity.ssid,
      password: entity.password,
      deviceId: entity.deviceId,
      targetIP: entity.targetIP,
      destPort: entity.destPort,
      receivePort: entity.receivePort,
      shakeData: entity.shakeData,
    );
  }

  /// Convert thành entity
  WiFiConfigEntity toEntity() {
    return WiFiConfigEntity(
      ssid: ssid,
      password: password,
      deviceId: deviceId,
      targetIP: targetIP,
      destPort: destPort,
      receivePort: receivePort,
      shakeData: shakeData,
    );
  }

  /// Factory constructor từ Map
  factory WiFiConfigModel.fromMap(Map<String, dynamic> map) {
    return WiFiConfigModel(
      ssid: map['ssid'] ?? '',
      password: map['password'] ?? '',
      deviceId: map['deviceId'] ?? '',
      targetIP: map['targetIP'] ?? '255.255.255.255',
      destPort: map['destPort'] ?? 5555,
      receivePort: map['receivePort'] ?? 5556,
      shakeData: List<int>.from(map['shakeData'] ?? [0x00, 0x00, 0x02, 0x5B]),
    );
  }

  /// Convert thành Map
  Map<String, dynamic> toMap() {
    return {
      'ssid': ssid,
      'password': password,
      'deviceId': deviceId,
      'targetIP': targetIP,
      'destPort': destPort,
      'receivePort': receivePort,
      'shakeData': shakeData,
    };
  }

  /// Copy with method
  WiFiConfigModel copyWith({
    String? ssid,
    String? password,
    String? deviceId,
    String? targetIP,
    int? destPort,
    int? receivePort,
    List<int>? shakeData,
  }) {
    return WiFiConfigModel(
      ssid: ssid ?? this.ssid,
      password: password ?? this.password,
      deviceId: deviceId ?? this.deviceId,
      targetIP: targetIP ?? this.targetIP,
      destPort: destPort ?? this.destPort,
      receivePort: receivePort ?? this.receivePort,
      shakeData: shakeData ?? this.shakeData,
    );
  }
}
