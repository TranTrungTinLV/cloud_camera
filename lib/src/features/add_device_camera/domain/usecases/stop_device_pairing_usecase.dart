import '../repositories/device_pairing_repository.dart';

/// UseCase dừng quá trình pairing thiết bị
class StopDevicePairingUseCase {
  final DevicePairingRepository repository;

  StopDevicePairingUseCase(this.repository);

  /// Dừng quá trình pairing
  Future<void> call() async {
    return repository.stopPairing();
  }
}
