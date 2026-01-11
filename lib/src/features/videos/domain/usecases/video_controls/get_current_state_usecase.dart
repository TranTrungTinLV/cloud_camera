// lib/src/features/videos/domain/usecases/video_controls/get_current_state_usecase.dart
/// UseCase để lấy trạng thái hiện tại của video control
///
/// Nhận đầu vào là device ID
/// Trả về VideoControl với trạng thái hiện tại
library;

import 'package:camera_app/src/features/videos/domain/entities/video_control.dart';
import 'package:camera_app/src/features/videos/domain/repositories/video_control_repository.dart';

class GetCurrentStateUseCase {
  final VideoControlRepository repository;

  GetCurrentStateUseCase(this.repository);

  Future<VideoControl> call(String deviceId) async {
    return await repository.getCurrentState(deviceId);
  }
}
