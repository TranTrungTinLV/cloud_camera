// lib/src/features/videos/domain/usecases/video_controls/get_video_bitrate_usecase.dart
/// UseCase để lấy bitrate hiện tại của video stream
///
/// Clean Architecture: UseCase chứa business logic và gọi Repository
library;

import '../../repositories/video_control_repository.dart';

class GetVideoBitrateUseCase {
  final VideoControlRepository repository;

  GetVideoBitrateUseCase({required this.repository});

  /// Lấy bitrate của video stream (Kbps)
  ///
  /// Returns: Bitrate value in Kbps (kilobits per second)
  /// Throws: Exception nếu không thể lấy bitrate từ native
  Future<double> call(String deviceId) async {
    if (deviceId.isEmpty) {
      throw Exception('Device ID không được để trống');
    }

    try {
      return await repository.getVideoBitRate(deviceId);
    } catch (e) {
      throw Exception('Không thể lấy bitrate: $e');
    }
  }
}
