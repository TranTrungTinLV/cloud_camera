import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';

class GetMotionSensitivityUseCase {
  final TuyaCameraRepository repo;
  GetMotionSensitivityUseCase(this.repo);
  Future<int?> call(String devId) => repo.getMotionSensitivity(devId);
}
