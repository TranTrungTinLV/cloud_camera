import 'package:camera_app/src/features/camera_settings/domain/entities/device_time.dart';
import 'package:camera_app/src/features/camera_settings/domain/repositories/device_time_repository.dart';

class SyncDeviceTimeUseCase {
  final DeviceTimeRepository repository;

  SyncDeviceTimeUseCase(this.repository);

  Future<bool> execute(DeviceTime deviceTime) async {
    return await repository.syncDeviceTime(deviceTime);
  }
}
