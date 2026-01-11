import 'package:camera_app/src/features/camera_settings/domain/repositories/device_binding_repositories.dart';

class ShareDeviceUseCase {
  final DeviceBindingRepository repo;
  ShareDeviceUseCase(this.repo);

  Future<void> call({
    required String did,
    required String sn,
    required String encrypt,
    required List<String> permissions,
    required String email,
  }) {
    return repo.shareDevice(did, sn, encrypt, permissions, email);
  }
}
