import 'package:camera_app/src/features/camera_settings/domain/entities/change_password_entity.dart';
import 'package:camera_app/src/features/camera_settings/domain/repositories/device_password_repository.dart';

class ChangeDevicePassword {
  final DevicePasswordRepository repository;

  ChangeDevicePassword(this.repository);

  Future<bool> call(ChangePasswordEntity params) {
    return repository.changeDevicePassword(params);
  }
}
