// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../domain/entities/device_pairing_entity.dart';

/// Model cho device pairing, xử lý JSON conversion
class DevicePairingModel extends DevicePairingEntity {
  const DevicePairingModel({
    required super.deviceId,
    required super.deviceName,
    required super.ssid,
    required super.password,
    required super.token,
    required super.status,
    super.errorMessage,
    super.iconUrl,
  });

  /// Tạo model từ entity
  factory DevicePairingModel.fromEntity(DevicePairingEntity entity) {
    return DevicePairingModel(
      deviceId: entity.deviceId,
      deviceName: entity.deviceName,
      ssid: entity.ssid,
      password: entity.password,
      token: entity.token,
      status: entity.status,
      errorMessage: entity.errorMessage,
      iconUrl: entity.iconUrl,
    );
  }

  /// Tạo model từ native result
  factory DevicePairingModel.fromNativeResult(Map<String, dynamic> result) {
    // 🔍 Debug: In ra data nhận được từ native
    debugPrint('📡 DevicePairingModel.fromNativeResult received: $result');

    // Xử lý status từ native
    PairingStatus status;
    String? errorMessage;

    if (result.containsKey('status')) {
      status = _statusFromString(result['status']?.toString());
      errorMessage = result['error']?.toString() ?? result['errorMessage']?.toString();
    } else if (result.containsKey('success')) {
      final success = result['success'] == true;
      status = success ? PairingStatus.success : PairingStatus.failed;
      errorMessage = success ? null : (result['error']?.toString() ?? 'Unknown error');
    } else {
      status = PairingStatus.failed;
      errorMessage = 'Invalid native result format';
    }

    return DevicePairingModel(
      deviceId: result['deviceId']?.toString() ?? '',
      deviceName: result['deviceName']?.toString() ?? 'Camera Device',
      ssid: result['ssid']?.toString() ?? '',
      password: result['password']?.toString() ?? '',
      token: result['token']?.toString() ?? '',
      status: status,
      errorMessage: errorMessage,
      iconUrl: result['deviceIcon']?.toString() ?? result['iconUrl']?.toString(),
    );
  }

  /// Tạo model từ JSON
  factory DevicePairingModel.fromJson(String source) =>
      DevicePairingModel.fromMap(json.decode(source) as Map<String, dynamic>);

  /// Tạo model từ Map
  factory DevicePairingModel.fromMap(Map<String, dynamic> map) {
    return DevicePairingModel(
      deviceId: map['deviceId']?.toString() ?? '',
      deviceName: map['deviceName']?.toString() ?? '',
      ssid: map['ssid']?.toString() ?? '',
      password: map['password']?.toString() ?? '',
      token: map['token']?.toString() ?? '',
      status: _statusFromString(map['status']?.toString()),
      errorMessage: map['errorMessage']?.toString(),
      iconUrl: map['iconUrl']?.toString(),
    );
  }

  /// Chuyển đổi model thành Map
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'deviceId': deviceId,
      'deviceName': deviceName,
      'ssid': ssid,
      'password': password,
      'token': token,
      'status': status.name,
      'errorMessage': errorMessage,
      'iconUrl': iconUrl,
    };
  }

  /// Chuyển đổi model thành JSON
  String toJson() => json.encode(toMap());

  /// Copy với các giá trị mới
  @override
  DevicePairingModel copyWith({
    String? deviceId,
    String? deviceName,
    String? ssid,
    String? password,
    String? token,
    PairingStatus? status,
    String? errorMessage,
    String? iconUrl,
  }) {
    return DevicePairingModel(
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

  /// Chuyển đổi string thành PairingStatus
  static PairingStatus _statusFromString(String? status) {
    switch (status?.toLowerCase()) {
      case 'initial':
        return PairingStatus.initial;
      case 'gettingtoken':
      case 'getting_token':
        return PairingStatus.gettingToken;
      case 'tokenready':
      case 'token_ready':
        return PairingStatus.tokenReady;
      case 'waiting':
        return PairingStatus.waiting;
      case 'scanned':
        return PairingStatus.scanned;
      case 'connecting':
        return PairingStatus.connecting;
      case 'connected':
        return PairingStatus.connected;
      case 'registering':
        return PairingStatus.registering;
      case 'deviceready':
      case 'device_ready':
        return PairingStatus.deviceReady;
      case 'success':
        return PairingStatus.success;
      case 'failed':
        return PairingStatus.failed;
      case 'timeout':
        return PairingStatus.timeout;
      default:
        return PairingStatus.initial;
    }
  }
}
