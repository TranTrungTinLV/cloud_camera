import 'package:camera_app/src/features/camera_settings/domain/entities/device_time.dart';
import 'package:camera_app/src/features/camera_settings/domain/repositories/device_time_repository.dart';

class GetDeviceTimeUseCase {
  final DeviceTimeRepository repository;

  GetDeviceTimeUseCase(this.repository);

  Future<DeviceTime?> execute(String deviceId) async {
    return await repository.getDeviceTime(deviceId);
  }
}
