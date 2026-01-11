import '../entities/change_password_entity.dart';

abstract class DevicePasswordRepository {
  Future<bool> changeDevicePassword(ChangePasswordEntity data);
}
