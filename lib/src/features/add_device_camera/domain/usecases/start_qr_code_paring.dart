import 'package:camera_app/src/features/add_device_camera/domain/repositories/device_pairing_repository.dart';

class StartQrCodePairingUseCase {
  final DevicePairingRepository repository;

  StartQrCodePairingUseCase(this.repository);

  Future<void> call(String url, int homeId, {int timeout = 100}) {
    return repository.startQrCodePairing(url, homeId, timeout: timeout);
  }
}
