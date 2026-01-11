import 'package:camera_app/src/features/camera_settings/domain/repositories/device_binding_repositories.dart';

class UnbindDeviceUseCase {
  final DeviceBindingRepository repository;
  UnbindDeviceUseCase(this.repository);

  Future<void> call(String did, String sCode) {
    return repository.unbindDevice(did, sCode);
  }
}
