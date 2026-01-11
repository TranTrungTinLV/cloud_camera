import 'package:camera_app/src/features/multi_tracking/domain/entities/multi_camera_init_result.dart';
import 'package:camera_app/src/features/multi_tracking/domain/repositories/multi_camera_repository.dart';

class InitializeMultiCameraUseCase {
  InitializeMultiCameraUseCase(this._repository);

  final MultiCameraRepository _repository;

  Future<MultiCameraInitResult?> call(String deviceId) {
    return _repository.initialize(deviceId);
  }
}
