import 'package:camera_app/src/features/camera_settings/domain/entities/device_binding_entity.dart';
import 'package:camera_app/src/features/camera_settings/domain/repositories/device_binding_repositories.dart';

class GetSCodeUseCase {
  final DeviceBindingRepository repository;
  GetSCodeUseCase(this.repository);

  Future<SCodeResult> call(String did) {
    return repository.checkSCode(did);
  }
}
