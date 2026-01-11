import 'package:camera_app/src/features/multi_tracking/domain/repositories/multi_camera_repository.dart';

class DisconnectAllCamerasUseCase {
  DisconnectAllCamerasUseCase(this._repository);

  final MultiCameraRepository _repository;

  Future<bool> call() => _repository.disconnectAll();
}
