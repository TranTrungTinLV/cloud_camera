import 'package:camera_app/src/features/add_device_camera/domain/repositories/wifi_config_repository.dart';

class CreateQRCodeUsecase {
  final WiFiConfigRepository repository;

  CreateQRCodeUsecase(this.repository);
  Future<String> call(String ssid, String password, String token, int timeout) async {
    return await repository.startConfigWifi(ssid, password, token, timeout);
  }
}
