/// -------------------------------------------------------------------------
/// 📁 establish_p2p_connection_use_case.dart
///
/// ✅ Mục đích:
/// Use case để thiết lập kết nối P2P
/// -------------------------------------------------------------------------
library;

import '../repositories/device_repository.dart';

class EstablishP2PConnectionUseCase {
  final DeviceRepository _deviceRepository;

  EstablishP2PConnectionUseCase(this._deviceRepository);

  /// Thiết lập kết nối P2P với thiết bị
  Future<bool> call({required String deviceId, required String ipAddress, required int port}) async {
    return await _deviceRepository.establishP2PConnection(deviceId: deviceId, ipAddress: ipAddress, port: port);
  }
}
