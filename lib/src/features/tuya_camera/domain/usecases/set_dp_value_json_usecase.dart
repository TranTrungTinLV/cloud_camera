import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';

class SetDpJsonValueUseCase {
  final TuyaCameraRepository repository;

  SetDpJsonValueUseCase(this.repository);

  Future<bool> call(Map<String, dynamic> dps, String deviceId) {
    return repository.setDpJsonValue(dps, deviceId);
  }
}
