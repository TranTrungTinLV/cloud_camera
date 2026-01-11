import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';

class SetMotionSensitivityUseCase {
  final TuyaCameraRepository repo;
  SetMotionSensitivityUseCase(this.repo);
  Future<bool> call(String devId, int level) => repo.setMotionSensitivity(devId, level);
}
