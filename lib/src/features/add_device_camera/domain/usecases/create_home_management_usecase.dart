import 'package:camera_app/src/features/add_device_camera/domain/repositories/wifi_config_repository.dart';

class CreateHomeManagementUsecase {
  final WiFiConfigRepository repository;

  CreateHomeManagementUsecase(this.repository);

  Future<int> call(String lat, String lon, String geoName) async {
    return await repository.addHomeWithName(lat, lon, geoName);
  }
}
