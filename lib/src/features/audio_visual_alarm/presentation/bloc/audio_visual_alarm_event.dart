// Lớp trừu tượng cho tất cả các sự kiện liên quan đến báo động âm quang
abstract class AudioVisualAlarmEvent {}

// Sự kiện để lấy cài đặt báo động âm quang từ thiết bị
class FetchAudioVisualAlarmSettingsEvent extends AudioVisualAlarmEvent {
  // ID của thiết bị cần lấy cài đặt
  final String deviceId;

  FetchAudioVisualAlarmSettingsEvent({required this.deviceId});
}

// Sự kiện để cập nhật cài đặt báo động âm quang trên thiết bị
class UpdateAudioVisualAlarmSettingsEvent extends AudioVisualAlarmEvent {
  // ID của thiết bị cần cập nhật
  final String deviceId;

  // Trạng thái bật/tắt tính năng báo động âm thanh
  final bool isAudioEnabled;

  // Trạng thái bật/tắt tính năng báo động đèn nhấp nháy
  final bool isFlashingEnabled;

  // Loại âm thanh báo động (nếu có)
  final String? soundType;

  UpdateAudioVisualAlarmSettingsEvent({
    required this.deviceId,
    required this.isAudioEnabled,
    required this.isFlashingEnabled,
    this.soundType,
  });
}
