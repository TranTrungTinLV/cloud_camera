/// -------------------------------------------------------------------------
/// 📁 authenticate_device_use_case.dart
///
/// ✅ Mục đích:
/// Use case để xác thực thiết bị với cả V1 và V2.
/// Tự động thử V1 trước, nếu thất bại thì thử V2.
/// -------------------------------------------------------------------------
library;

import 'package:flutter/foundation.dart';

import '../entities/auth_result_entity.dart';
import '../repositories/device_repository.dart';

class AuthenticateDeviceUseCase {
  final DeviceRepository _repository;

  AuthenticateDeviceUseCase(this._repository);

  /// Xác thực thiết bị với auto-fallback từ V1 sang V2
  Future<AuthResultEntity> call({required String deviceId, required String sessionId}) async {
    try {
      debugPrint('🔐 [AuthenticateDevice] Thử xác thực V1 cho device: $deviceId');

      // Thử V1 trước
      final v1Result = await _repository.authenticateV1(deviceId: deviceId, sessionId: sessionId);

      if (v1Result.isSuccess) {
        debugPrint('✅ [AuthenticateDevice] V1 thành công');
        return v1Result;
      }

      debugPrint('⚠️ [AuthenticateDevice] V1 thất bại, thử V2');

      // Nếu V1 thất bại, thử V2
      final v2Result = await _repository.authenticateV2(deviceId: deviceId, sessionId: sessionId);

      if (v2Result.isSuccess) {
        debugPrint('✅ [AuthenticateDevice] V2 thành công');
        return v2Result;
      }

      debugPrint('❌ [AuthenticateDevice] Cả V1 và V2 đều thất bại');
      return AuthResultEntity(
        status: 401,
        message: 'Xác thực thất bại với cả V1 và V2',
        isSuccess: false,
        deviceId: deviceId,
      );
    } catch (e) {
      debugPrint('❌ [AuthenticateDevice] Exception: $e');
      return AuthResultEntity(status: 500, message: 'Lỗi xác thực: $e', isSuccess: false, deviceId: deviceId);
    }
  }
}
