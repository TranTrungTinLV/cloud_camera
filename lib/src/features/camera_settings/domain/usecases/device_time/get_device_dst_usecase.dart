import 'package:camera_app/src/features/camera_settings/domain/repositories/device_time_repository.dart';

class GetDeviceDSTUseCase {
  final DeviceTimeRepository repository;

  GetDeviceDSTUseCase(this.repository);

  Future<bool?> execute(String deviceId) async {
    return await repository.getDeviceDST(deviceId);
  }
}
