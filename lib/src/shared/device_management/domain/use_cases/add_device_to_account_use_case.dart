/// -------------------------------------------------------------------------
/// 📁 add_device_to_account_use_case.dart
///
/// ✅ Mục đích:
/// Use case để thêm thiết bị vào account
/// -------------------------------------------------------------------------
library;

import '../repositories/device_repository.dart';

class AddDeviceToAccountUseCase {
  final DeviceRepository _deviceRepository;

  AddDeviceToAccountUseCase(this._deviceRepository);

  /// Thêm thiết bị vào account
  Future<bool> call({required String sessionToken, required String deviceId, required String deviceAlias}) async {
    return await _deviceRepository.addDeviceToAccount(
      sessionToken: sessionToken,
      deviceId: deviceId,
      deviceAlias: deviceAlias,
    );
  }
}
