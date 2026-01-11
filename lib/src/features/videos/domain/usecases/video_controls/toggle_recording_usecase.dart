// lib/src/features/videos/domains/usecases/toggle_recording_usecase.dart
import 'package:camera_app/src/features/videos/domain/entities/video_control.dart';
import 'package:camera_app/src/features/videos/domain/repositories/video_control_repository.dart';

/// UseCase xử lý việc bật/tắt ghi hình
///
/// Nhận đầu vào là device ID và trạng thái bật/tắt
/// Trả về VideoControl với trạng thái ghi hình đã cập nhật

class ToggleRecordingUseCase {
  final VideoControlRepository repository;

  ToggleRecordingUseCase(this.repository);

  Future<VideoControl> call(String deviceId, bool enable) async {
    return await repository.toggleRecording(deviceId, enable);
  }
}
