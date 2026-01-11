/// -------------------------------------------------------------------------
/// 📁 send_device_info_use_case.dart
///
/// ✅ Mục đích:
/// Use case để gửi thông tin device tới server
/// -------------------------------------------------------------------------
library;

import '../repositories/device_repository.dart';

class SendDeviceInfoUseCase {
  final DeviceRepository _deviceRepository;

  SendDeviceInfoUseCase(this._deviceRepository);

  /// Gửi thông tin device tới server
  Future<Map<String, dynamic>> call({
    required String sessionToken,
    required String deviceId,
    required Map<String, dynamic> deviceInfo,
  }) async {
    return await _deviceRepository.sendDeviceInfo(
      sessionToken: sessionToken,
      deviceId: deviceId,
      deviceInfo: deviceInfo,
    );
  }
}
