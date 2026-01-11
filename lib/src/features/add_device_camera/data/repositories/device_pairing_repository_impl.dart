import '../../domain/entities/device_pairing_entity.dart';
import '../../domain/entities/qr_pairing_config_entity.dart';
import '../../domain/repositories/device_pairing_repository.dart';
import '../datasources/device_pairing_remote_datasource.dart';

/// Implementation của DevicePairingRepository
class DevicePairingRepositoryImpl implements DevicePairingRepository {
  final DevicePairingRemoteDataSource remoteDataSource;

  DevicePairingRepositoryImpl({required this.remoteDataSource});

  @override
  QrPairingConfigEntity processQrData(String rawData) {
    final model = remoteDataSource.processQrData(rawData);

    // Chuyển đổi model thành entity
    return QrPairingConfigEntity(
      qrCodeData: model.qrCodeData,
      // url: model.url,
      ssid: model.ssid,
      password: model.password,
      token: model.token,
      // base64Image: model.base64Image,
    );
  }

  @override
  Future<bool> startPairingProcess({
    required String ssid,
    required String password,
    required String token,
    int timeout = 100,
    // required String url,
  }) async {
    return remoteDataSource.startPairingProcess(
      ssid: ssid,
      password: password,
      token: token,
      timeout: timeout,
      // url: url,
    );
  }

  @override
  Stream<DevicePairingEntity> listenPairingResult() {
    return remoteDataSource.listenPairingResult().map((model) {
      // Chuyển đổi model thành entity
      return DevicePairingEntity(
        deviceId: model.deviceId,
        deviceName: model.deviceName,
        ssid: model.ssid,
        password: model.password,
        token: model.token,
        status: model.status,
        errorMessage: model.errorMessage,
        iconUrl: model.iconUrl,
      );
    });
  }

  @override
  Future<void> stopPairing() async {
    return remoteDataSource.stopPairing();
  }

  @override
  Future<void> startQrCodePairing(String url, int homeId, {int timeout = 100}) {
    // TODO: implement startQrCodePairing
    return remoteDataSource.startQrCodePairing(url, homeId);
  }

  
}
