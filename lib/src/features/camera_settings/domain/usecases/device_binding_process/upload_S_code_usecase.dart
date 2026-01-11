import 'package:camera_app/src/features/camera_settings/domain/repositories/device_binding_repositories.dart';

class UploadSCodeUseCase {
  final DeviceBindingRepository repository;
  UploadSCodeUseCase(this.repository);

  Future<void> call(String did, String sCode) {
    return repository.uploadSCode(did, sCode);
  }
}
