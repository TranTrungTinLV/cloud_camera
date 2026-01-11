import '../entities/device_pairing_entity.dart';
import '../entities/qr_pairing_config_entity.dart';

/// Repository interface cho device pairing
abstract class DevicePairingRepository {
  /// Xử lý dữ liệu QR code thô và trả về config
  QrPairingConfigEntity processQrData(String rawData);

  /// Bắt đầu quá trình pairing thiết bị
  Future<bool> startPairingProcess({
    required String ssid,
    required String password,
    required String token,

    // required String url,
    int timeout = 100,
  });

  /// Bắt đầu scanQR
  Future<void> startQrCodePairing(String url, int homeId, {int timeout = 100});

  /// Lắng nghe kết quả pairing từ native
  Stream<DevicePairingEntity> listenPairingResult();

  /// Dừng quá trình pairing
  Future<void> stopPairing();

  // NB-IoT Device Methods
}
