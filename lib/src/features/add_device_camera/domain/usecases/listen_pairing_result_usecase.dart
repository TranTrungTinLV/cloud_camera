import '../entities/device_pairing_entity.dart';
import '../repositories/device_pairing_repository.dart';

/// UseCase lắng nghe kết quả pairing từ thiết bị
class ListenPairingResultUseCase {
  final DevicePairingRepository repository;

  ListenPairingResultUseCase(this.repository);

  /// Stream lắng nghe kết quả pairing
  Stream<DevicePairingEntity> call() {
    return repository.listenPairingResult();
  }
}
