import 'package:camera_app/src/features/multi_tracking/domain/repositories/multi_camera_repository.dart';

class StartMultiPreviewUseCase {
  StartMultiPreviewUseCase(this._repository);

  final MultiCameraRepository _repository;

  Future<bool> call(String deviceId) => _repository.startPreview(deviceId);
}
