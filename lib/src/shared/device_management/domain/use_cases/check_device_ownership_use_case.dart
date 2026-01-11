/// -------------------------------------------------------------------------
/// 📁 check_device_ownership_use_case.dart
///
/// ✅ Mục đích:
/// Use case để kiểm tra ownership của thiết bị
/// -------------------------------------------------------------------------
library;

import '../repositories/device_repository.dart';

class CheckDeviceOwnershipUseCase {
  final DeviceRepository _deviceRepository;

  CheckDeviceOwnershipUseCase(this._deviceRepository);

  /// Kiểm tra ownership của thiết bị
  Future<bool> call({required String sessionToken, required String deviceId}) async {
    return await _deviceRepository.checkDeviceOwnership(sessionToken: sessionToken, deviceId: deviceId);
  }
}
