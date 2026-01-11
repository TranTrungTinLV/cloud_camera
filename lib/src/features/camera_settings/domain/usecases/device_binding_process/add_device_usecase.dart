import 'package:camera_app/src/features/camera_settings/domain/entities/device_binding_entity.dart';
import 'package:camera_app/src/features/camera_settings/domain/repositories/device_binding_repositories.dart';

class AddDeviceUseCase {
  final DeviceBindingRepository repository;
  AddDeviceUseCase(this.repository);

  Future<void> call(DeviceBindingEntity device) {
    return repository.addDevice(device);
  }
}
