// Giao diện repository cho tính năng phát hiện chuyển động
// Định nghĩa các phương thức cần thiết để làm việc với thiết bị camera
abstract class MotionDetectionRepository {
  // Lấy cài đặt phát hiện chuyển động từ thiết bị
  Future<Map<String, dynamic>> getMotionDetectionSettings(String deviceId, String channelId);

  // Cập nhật cài đặt phát hiện chuyển động trên thiết bị
  Future<bool> updateMotionDetectionSettings(
    String deviceId,
    String channelId, {
    required bool enabled,
    required String sensitivity,
  });
}
