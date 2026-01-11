/// -------------------------------------------------------------------------
/// 📁 authenticate_device_v2_use_case.dart
///
/// ✅ Mục đích:
/// Use case để xác thực thiết bị với P2P version 2
/// -------------------------------------------------------------------------
library;

import '../entities/auth_result_entity.dart';
import '../repositories/device_repository.dart';

class AuthenticateDeviceV2UseCase {
  final DeviceRepository _deviceRepository;

  AuthenticateDeviceV2UseCase(this._deviceRepository);

  /// Thực hiện xác thực device với P2P version 2
  Future<AuthResultEntity> call({required String deviceId, required String sessionId}) async {
    return await _deviceRepository.authenticateV2(deviceId: deviceId, sessionId: sessionId);
  }
}
