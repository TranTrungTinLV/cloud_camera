import 'package:camera_app/src/features/camera_settings/data/datasources/device_password_remote_data_source.dart';
import 'package:camera_app/src/features/camera_settings/domain/entities/change_password_entity.dart';
import 'package:camera_app/src/features/camera_settings/domain/repositories/device_password_repository.dart';

class DevicePasswordRepositoryImpl implements DevicePasswordRepository {
  final DevicePasswordRemoteDataSource remote;

  DevicePasswordRepositoryImpl(this.remote);

  @override
  Future<bool> changeDevicePassword(ChangePasswordEntity data) {
    return remote.changeDevicePassword(data.did, data.oldPassword, data.newPassword);
  }
}
