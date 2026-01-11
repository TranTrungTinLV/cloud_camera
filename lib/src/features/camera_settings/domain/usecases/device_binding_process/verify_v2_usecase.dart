import 'package:camera_app/src/features/camera_settings/domain/entities/device_binding_entity.dart';
import 'package:camera_app/src/features/camera_settings/domain/repositories/device_binding_repositories.dart';

class VerifyV2UseCase {
  final DeviceBindingRepository repository;
  VerifyV2UseCase(this.repository);

  Future<AuthResult> call(String did, String user, String pwd, String secret, String attr3) {
    return repository.verifyV2(did, user, pwd, secret, attr3);
  }
}
