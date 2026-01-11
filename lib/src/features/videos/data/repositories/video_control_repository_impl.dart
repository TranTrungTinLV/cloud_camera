// lib/src/features/videos/data/repositories/video_control_repository_impl.dart
/// Triển khai Repository cho điều khiển video
///
/// Kết nối giữa tầng Domain và Data, chuyển đổi giữa Entity và Model
library;

import '../../domain/entities/video_control.dart';
import '../../domain/repositories/video_control_repository.dart';
import '../datasources/mock_video_control_datasource.dart';
import '../models/video_control_model.dart';

class VideoControlRepositoryImpl implements VideoControlRepository {
  final MockVideoControlDataSource dataSource;

  VideoControlRepositoryImpl({required this.dataSource});

  @override
  Future<VideoControl> toggleVoice(String deviceId, bool enable) async {
    final response = await dataSource.toggleVoice(deviceId, enable);

    // Lấy trạng thái hiện tại và cập nhật
    final currentState = await dataSource.getCurrentState(deviceId);
    return VideoControlModel.fromJson(currentState);
  }

  @override
  Future<VideoControl> setVideoQuality(String deviceId, int quality) async {
    final response = await dataSource.setVideoQuality(deviceId, quality);

    // Lấy trạng thái hiện tại và cập nhật
    final currentState = await dataSource.getCurrentState(deviceId);

    // Tạo VideoControlModel với thông tin từ response
    return VideoControlModel(
      isVoiceOn: currentState['isVoiceOn'] ?? false,
      quality: response['quality'] ?? currentState['quality'] ?? 1,
      screenshotPath: currentState['screenshotPath'],
      isRecording: currentState['isRecording'] ?? false,
      recordingPath: currentState['recordingPath'],
      isTalkOn: currentState['isTalkOn'] ?? false,
    );
  }

  @override
  Future<VideoControl> takeScreenshot(String deviceId, int channel, bool? isFavorite) async {
    final response = await dataSource.takeScreenshot(deviceId, channel, isFavorite);

    // Lấy trạng thái hiện tại và cập nhật
    final currentState = await dataSource.getCurrentState(deviceId);
    return VideoControlModel.fromJson(currentState);
  }

  @override
  Future<VideoControl> toggleRecording(String deviceId, bool enable) async {
    final response = await dataSource.toggleRecording(deviceId, enable);

    // Lấy trạng thái hiện tại và cập nhật
    final currentState = await dataSource.getCurrentState(deviceId);
    return VideoControlModel.fromJson(currentState);
  }

  @override
  Future<VideoControl> toggleTalk(String deviceId, bool enable) async {
    final response = await dataSource.toggleTalk(deviceId, enable);

    // Lấy trạng thái hiện tại và cập nhật
    final currentState = await dataSource.getCurrentState(deviceId);
    return VideoControlModel.fromJson(currentState);
  }

  @override
  Future<VideoControl> getCurrentState(String deviceId) async {
    final currentState = await dataSource.getCurrentState(deviceId);
    return VideoControlModel.fromJson(currentState);
  }

  @override
  Future<int> getVideoQuality(String deviceId) {
    return dataSource.getVideoQuality(deviceId);
  }

  @override
  Future<double> getVideoBitRate(String deviceId) {
    return dataSource.getVideoBitRate(deviceId);
  }
}
