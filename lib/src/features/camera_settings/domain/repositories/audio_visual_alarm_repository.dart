// Giao diện repository cho tính năng báo động âm quang
// Định nghĩa các phương thức cần thiết để làm việc với thiết bị camera
abstract class AudioVisualAlarmRepository {
  // Lấy cài đặt báo động âm quang từ thiết bị
  Future<Map<String, dynamic>> getAudioVisualAlarmSettings(String deviceId);
  // Cập nhật cài đặt báo động âm quang trên thiết bị
  Future<bool> updateAudioVisualAlarmSettings(
    String deviceId, {
    required bool isAudioEnabled,
    required bool isFlashingEnabled,
    String? soundType,
  });
}
