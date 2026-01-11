import 'package:camera_app/src/features/multi_tracking/domain/entities/video_split_info.dart';
import 'package:camera_app/src/features/multi_tracking/domain/repositories/multi_camera_repository.dart';

class GetCameraVideoSegmentationUseCase {
  GetCameraVideoSegmentationUseCase(this._repository);

  final MultiCameraRepository _repository;

  Future<VideoSegmentationModel?> call(String deviceId) {
    return _repository.getCameraVideoSegmentationModel(deviceId);
  }
}
