/// -------------------------------------------------------------------------
/// 📁 auth_result_model.dart
///
/// ✅ Mục đích:
/// Model cho auth result entity với JSON serialization.
/// Chuyển đổi giữa JSON và AuthResultEntity.
/// -------------------------------------------------------------------------
library;

import '../../domain/entities/auth_result_entity.dart';

class AuthResultModel extends AuthResultEntity {
  const AuthResultModel({
    required super.status,
    required super.message,
    required super.isSuccess,
    super.sessionToken,
    super.deviceId,
    super.authVersion,
    super.deviceInfo,
    super.capabilities,
    super.secureChannel,
  });

  /// Tạo AuthResultModel từ JSON
  factory AuthResultModel.fromJson(Map<String, dynamic> json) {
    return AuthResultModel(
      status: json['status'] as int,
      message: json['message'] as String,
      isSuccess: json['success'] as bool? ?? (json['status'] == 200),
      sessionToken: json['sessionToken'] as String?,
      deviceId: json['deviceId'] as String?,
      authVersion: json['authVersion'] as String?,
      deviceInfo: json['deviceInfo'] as Map<String, dynamic>?,
      capabilities: json['capabilities'] as Map<String, dynamic>?,
      secureChannel: json['secureChannel'] as bool?,
    );
  }

  /// Chuyển AuthResultModel thành JSON
  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'message': message,
      'success': isSuccess,
      'sessionToken': sessionToken,
      'deviceId': deviceId,
      'authVersion': authVersion,
      'deviceInfo': deviceInfo,
      'capabilities': capabilities,
      'secureChannel': secureChannel,
    };
  }

  /// Chuyển từ AuthResultEntity sang AuthResultModel
  factory AuthResultModel.fromEntity(AuthResultEntity entity) {
    return AuthResultModel(
      status: entity.status,
      message: entity.message,
      isSuccess: entity.isSuccess,
      sessionToken: entity.sessionToken,
      deviceId: entity.deviceId,
      authVersion: entity.authVersion,
      deviceInfo: entity.deviceInfo,
      capabilities: entity.capabilities,
      secureChannel: entity.secureChannel,
    );
  }

  /// Chuyển thành AuthResultEntity
  AuthResultEntity toEntity() {
    return AuthResultEntity(
      status: status,
      message: message,
      isSuccess: isSuccess,
      sessionToken: sessionToken,
      deviceId: deviceId,
      authVersion: authVersion,
      deviceInfo: deviceInfo,
      capabilities: capabilities,
      secureChannel: secureChannel,
    );
  }
}
