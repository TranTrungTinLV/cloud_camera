/// -------------------------------------------------------------------------
/// 📁 auth_result_entity.dart
///
/// ✅ Mục đích:
/// Entity đại diện cho kết quả xác thực thiết bị.
/// Bao gồm thông tin session, token và device capabilities.
/// -------------------------------------------------------------------------
library;

import 'package:equatable/equatable.dart';

/// Entity đại diện cho kết quả xác thực
class AuthResultEntity extends Equatable {
  final int status;
  final String message;
  final String? sessionToken;
  final bool isSuccess;
  final String? deviceId;
  final String? authVersion; // V1 hoặc V2
  final Map<String, dynamic>? deviceInfo;
  final Map<String, dynamic>? capabilities;
  final bool? secureChannel;

  const AuthResultEntity({
    required this.status,
    required this.message,
    required this.isSuccess,
    this.sessionToken,
    this.deviceId,
    this.authVersion,
    this.deviceInfo,
    this.capabilities,
    this.secureChannel,
  });

  AuthResultEntity copyWith({
    int? status,
    String? message,
    String? sessionToken,
    bool? isSuccess,
    String? deviceId,
    String? authVersion,
    Map<String, dynamic>? deviceInfo,
    Map<String, dynamic>? capabilities,
    bool? secureChannel,
  }) {
    return AuthResultEntity(
      status: status ?? this.status,
      message: message ?? this.message,
      sessionToken: sessionToken ?? this.sessionToken,
      isSuccess: isSuccess ?? this.isSuccess,
      deviceId: deviceId ?? this.deviceId,
      authVersion: authVersion ?? this.authVersion,
      deviceInfo: deviceInfo ?? this.deviceInfo,
      capabilities: capabilities ?? this.capabilities,
      secureChannel: secureChannel ?? this.secureChannel,
    );
  }

  @override
  List<Object?> get props => [
    status,
    message,
    sessionToken,
    isSuccess,
    deviceId,
    authVersion,
    deviceInfo,
    capabilities,
    secureChannel,
  ];

  @override
  String toString() {
    return 'AuthResultEntity(status: $status, isSuccess: $isSuccess, authVersion: $authVersion)';
  }
}
