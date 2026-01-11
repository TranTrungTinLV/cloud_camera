import 'package:camera_app/src/features/camera_settings/domain/repositories/device_time_repository.dart';

class GetDeviceTimezoneUseCase {
  final DeviceTimeRepository repository;

  GetDeviceTimezoneUseCase(this.repository);

  Future<int?> execute(String deviceId) async {
    return await repository.getDeviceTimezone(deviceId);
  }
}
