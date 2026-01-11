// lib/src/features/videos/domains/usecases/toggle_talk_usecase.dart
/// UseCase xử lý việc bật/tắt đàm thoại
///
/// Nhận đầu vào là device ID và trạng thái bật/tắt
/// Trả về VideoControl với trạng thái đàm thoại đã cập nhật
library;

import 'package:camera_app/src/features/videos/domain/entities/video_control.dart';
import 'package:camera_app/src/features/videos/domain/repositories/video_control_repository.dart';

class ToggleTalkUseCase {
  final VideoControlRepository repository;

  ToggleTalkUseCase(this.repository);

  Future<VideoControl> call(String deviceId, bool enable) async {
    return await repository.toggleTalk(deviceId, enable);
  }
}
