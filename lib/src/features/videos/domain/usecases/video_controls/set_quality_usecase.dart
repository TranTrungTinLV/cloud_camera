// lib/src/features/videos/domains/usecases/set_quality_usecase.dart
/// UseCase xử lý việc thay đổi chất lượng video
///
/// Nhận đầu vào là device ID và mức chất lượng
/// Trả về VideoControl với chất lượng đã cập nhật
library;

import '../../entities/video_control.dart';
import '../../repositories/video_control_repository.dart';

class SetQualityUseCase {
  final VideoControlRepository repository;

  SetQualityUseCase(this.repository);

  Future<VideoControl> call(String deviceId, int quality) async {
    return await repository.setVideoQuality(deviceId, quality);
  }
}
