import '../repositories/tuya_camera_repository.dart';

class UpdateCameraNameUseCase {
  final TuyaCameraRepository repository;
  UpdateCameraNameUseCase(this.repository);

  Future<bool> call(String deviceId, String newName) {
    return repository.updateNameDevice(deviceId, newName);
  }
}
