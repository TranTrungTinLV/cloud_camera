import 'package:camera_app/src/features/videos/domain/repositories/video_control_repository.dart';

class GetQualityUseCase {
  final VideoControlRepository repository;
  GetQualityUseCase(this.repository);

  Future<int> call(String deviceId) => repository.getVideoQuality(deviceId);
}
