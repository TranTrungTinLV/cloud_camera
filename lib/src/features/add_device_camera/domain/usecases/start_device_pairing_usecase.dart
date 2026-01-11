import '../entities/qr_pairing_config_entity.dart';
import '../repositories/device_pairing_repository.dart';

/// UseCase bắt đầu quá trình pairing thiết bị
class StartDevicePairingUseCase {
  final DevicePairingRepository repository;

  StartDevicePairingUseCase(this.repository);

  /// Bắt đầu pairing với config từ QR code
  Future<bool> call(QrPairingConfigEntity config, {int timeout = 100}) async {
    if (!config.isValid) {
      throw Exception('QR config không hợp lệ');
    }

    return repository.startPairingProcess(
      ssid: config.ssid!,
      password: config.password!,
      // url: config.url!,
      token: config.token!,
      timeout: timeout,
    );
  }
}
