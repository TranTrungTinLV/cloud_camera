import 'package:camera_app/src/features/multi_tracking/domain/repositories/multi_camera_repository.dart';

class ConnectMultiCameraUseCase {
  ConnectMultiCameraUseCase(this._repository);

  final MultiCameraRepository _repository;

  Future<bool> call(String deviceId) => _repository.connect(deviceId);
}
