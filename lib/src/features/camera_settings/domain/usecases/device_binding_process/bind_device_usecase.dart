import 'package:camera_app/src/features/camera_settings/domain/entities/device_binding_entity.dart';
import 'package:camera_app/src/features/camera_settings/domain/repositories/device_binding_repositories.dart';

class BindDeviceUseCase {
  final DeviceBindingRepository repository;
  BindDeviceUseCase(this.repository);

  Future<BindResult> call(DeviceBindingEntity device) {
    return repository.bindDevice(device);
  }
}
