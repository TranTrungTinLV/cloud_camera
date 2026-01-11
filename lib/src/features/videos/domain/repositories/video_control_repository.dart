/// Repository interface cho điều khiển video
///
/// Định nghĩa các phương thức để tương tác với các tính năng điều khiển video
library;

import 'package:camera_app/src/features/videos/domain/entities/video_control.dart';

abstract class VideoControlRepository {
  /// Bật/tắt âm thanh
  Future<VideoControl> toggleVoice(String deviceId, bool enable);

  /// Đặt chất lượng video
  Future<VideoControl> setVideoQuality(String deviceId, int quality);

  Future<int> getVideoQuality(String deviceId);

  /// Lấy bitrate hiện tại của video (Kbps)
  Future<double> getVideoBitRate(String deviceId);

  /// Chụp ảnh màn hình
  Future<VideoControl> takeScreenshot(String deviceId, int channel, bool? isFavorite);

  /// Bật/tắt ghi hình
  Future<VideoControl> toggleRecording(String deviceId, bool enable);

  /// Bật/tắt đàm thoại
  Future<VideoControl> toggleTalk(String deviceId, bool enable);

  /// Lấy trạng thái hiện tại
  Future<VideoControl> getCurrentState(String deviceId);
}
