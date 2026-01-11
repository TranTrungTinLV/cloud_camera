// Giao diện định nghĩa các chức năng của repository quản lý thời gian phát hiện
abstract class DetectionTimeRepository {
  /// Lấy cài đặt thời gian phát hiện từ thiết bị
  Future<Map<String, dynamic>> getDetectionTimeSettings(String deviceId);

  /// Cập nhật cài đặt thời gian phát hiện trên thiết bị
  Future<bool> updateDetectionTimeSettings(
    String deviceId, {
    required bool eveningModeEnabled,
    required bool dayTimeModeEnabled,
    required Map<String, dynamic>? customTimeSettings,
  });
}
