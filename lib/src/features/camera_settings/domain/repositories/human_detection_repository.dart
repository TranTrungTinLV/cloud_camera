// Giao diện repository cho tính năng phát hiện hình người
// Định nghĩa các phương thức cần thiết để làm việc với thiết bị camera
abstract class HumanDetectionRepository {
  // Lấy cài đặt phát hiện hình người từ thiết bị
  Future<Map<String, dynamic>> getHumanDetectionSettings(String deviceId);

  // Cập nhật cài đặt phát hiện hình người trên thiết bị
  Future<bool> updateHumanDetectionSettings(String deviceId, {required bool enabled, required String sensitivity});
}
