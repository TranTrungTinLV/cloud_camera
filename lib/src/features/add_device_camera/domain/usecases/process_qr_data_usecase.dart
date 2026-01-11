import '../entities/qr_pairing_config_entity.dart';
import '../repositories/device_pairing_repository.dart';

/// UseCase xử lý dữ liệu QR code
class ProcessQrDataUseCase {
  final DevicePairingRepository repository;

  ProcessQrDataUseCase(this.repository);

  /// Xử lý dữ liệu QR và trả về config
  QrPairingConfigEntity call(String rawData) {
    return repository.processQrData(rawData);
  }
}
