import 'package:camera_app/src/features/camera_settings/domain/entities/device_binding_entity.dart';

abstract class DeviceBindingRepository {
  Future<void> addDevice(DeviceBindingEntity device);
  Future<SCodeResult> checkSCode(String did);
  Future<void> unbindDevice(String did, String sCode);
  Future<BindResult> bindDevice(DeviceBindingEntity device);
  Future<void> uploadSCode(String did, String sCode);
  Future<AuthResult> verifyV2(String did, String user, String pwd, String secret, String attr3);
  Future<void> shareDevice(String did, String sn, String encrypt, List<String> permissions, String email);
  Future<void> updateSharedUserPermissions({
    required String deviceId,
    required String userEmail,
    required List<String> permissions,
  });
}
