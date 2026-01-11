import 'package:camera_app/src/features/camera_settings/domain/repositories/device_binding_repositories.dart';

class UpdateSharedUserPermissionsUseCase {
  final DeviceBindingRepository repository;

  UpdateSharedUserPermissionsUseCase(this.repository);

  Future<void> call({required String deviceId, required String userEmail, required List<String> permissions}) {
    return repository.updateSharedUserPermissions(deviceId: deviceId, userEmail: userEmail, permissions: permissions);
  }
}
