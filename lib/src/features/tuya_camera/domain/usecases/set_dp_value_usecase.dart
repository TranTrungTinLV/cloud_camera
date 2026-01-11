import '../repositories/tuya_camera_repository.dart';

class SetDpValueUseCase {
  final TuyaCameraRepository repository;

  SetDpValueUseCase(this.repository);

  Future<bool> call(String deviceId, String dpCode, bool value) {
    return repository.setDpValue(deviceId, dpCode, value);
  }
}
