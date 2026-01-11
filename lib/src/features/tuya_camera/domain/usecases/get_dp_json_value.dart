import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';

class GetDpJsonValueUseCase {
  final TuyaCameraRepository repository;

  GetDpJsonValueUseCase(this.repository);

  Future<String?> call(String deviceId, String dpCode) {
    return repository.getDpJsonValue(deviceId, dpCode);
  }
}
