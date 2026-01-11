import 'package:camera_app/src/features/camera_settings/domain/entities/device_binding_entity.dart';
import 'package:camera_app/src/features/camera_settings/domain/entities/share_user_device_entity.dart';
import 'package:camera_app/src/features/camera_settings/domain/repositories/device_binding_repositories.dart';

class DeviceBindingRepositoryImpl implements DeviceBindingRepository {
  // final DeviceBindingRemoteDataSource remote;

  // DeviceBindingRepositoryImpl(this.remote);

  @override
  Future<void> addDevice(DeviceBindingEntity device) => Future.value();

  @override
  Future<SCodeResult> checkSCode(String did) => Future.value(SCodeResult(isValid: true, sCode: ''));

  @override
  Future<void> unbindDevice(String did, String sCode) => Future.value();

  @override
  Future<BindResult> bindDevice(DeviceBindingEntity device) => Future.value(BindResult());

  @override
  Future<void> uploadSCode(String did, String sCode) => Future.value();

  @override
  Future<AuthResult> verifyV2(String did, String user, String pwd, String secret, String attr3) =>
      Future.value(AuthResult(result: ''));
  @override
  Future<void> shareDevice(String did, String sn, String encrypt, List<String> permissions, String email) {
    return Future.value();
  }

  @override
  Future<List<SharedUserEntity>> getSharedUsers(String deviceId) {
    return Future.value([]);
  }

  @override
  Future<void> updateSharedUserPermissions({
    required String deviceId,
    required String userEmail,
    required List<String> permissions,
  }) async {
    // This method is not implemented in the remote data source.
    // You can implement it if needed or throw an exception.
    return Future.value();
  }
}
