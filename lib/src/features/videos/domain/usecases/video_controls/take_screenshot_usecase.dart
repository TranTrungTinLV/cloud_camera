// lib/src/features/videos/domains/usecases/take_screenshot_usecase.dart
/// UseCase xử lý việc chụp ảnh màn hình
///
/// Nhận đầu vào là device ID và channel
/// Trả về VideoControl với đường dẫn ảnh đã chụp
library;

import 'package:camera_app/src/features/videos/domain/entities/video_control.dart';
import 'package:camera_app/src/features/videos/domain/repositories/video_control_repository.dart';

class TakeScreenshotUseCase {
  final VideoControlRepository repository;

  TakeScreenshotUseCase(this.repository);

  Future<VideoControl> call(String deviceId, int channel, bool? isFavorite) async {
    return await repository.takeScreenshot(deviceId, channel, isFavorite);
  }
}
