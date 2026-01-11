/// -------------------------------------------------------------------------
/// 📁 authenticate_device_v1_use_case.dart
///
/// ✅ Mục đích:
/// Use case để xác thực thiết bị với P2P version 1
/// -------------------------------------------------------------------------
library;

import '../entities/auth_result_entity.dart';
import '../repositories/device_repository.dart';

class AuthenticateDeviceV1UseCase {
  final DeviceRepository _deviceRepository;

  AuthenticateDeviceV1UseCase(this._deviceRepository);

  /// Thực hiện xác thực device với P2P version 1
  Future<AuthResultEntity> call({required String deviceId, required String sessionId}) async {
    return await _deviceRepository.authenticateV1(deviceId: deviceId, sessionId: sessionId);
  }
}
