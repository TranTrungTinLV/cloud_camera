import 'package:camera_app/src/features/multi_tracking/domain/repositories/multi_camera_repository.dart';

class DisconnectMultiCameraUseCase {
  DisconnectMultiCameraUseCase(this._repository);

  final MultiCameraRepository _repository;

  Future<bool> call(String deviceId) => _repository.disconnect(deviceId);
}

