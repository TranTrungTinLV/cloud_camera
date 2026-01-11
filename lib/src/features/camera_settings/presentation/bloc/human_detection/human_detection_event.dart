// Lớp trừu tượng cho tất cả các sự kiện liên quan đến phát hiện hình người
abstract class HumanDetectionEvent {}

// Sự kiện để lấy cài đặt phát hiện hình người từ thiết bị
class FetchHumanDetectionSettingsEvent extends HumanDetectionEvent {
  // ID của thiết bị cần lấy cài đặt
  final String deviceId;

  FetchHumanDetectionSettingsEvent({required this.deviceId});
}

// Sự kiện để cập nhật cài đặt phát hiện hình người trên thiết bị
class UpdateHumanDetectionSettingsEvent extends HumanDetectionEvent {
  // ID của thiết bị cần cập nhật
  final String deviceId;

  // Trạng thái bật/tắt tính năng phát hiện hình người
  final bool enabled;

  // Độ nhạy của tính năng (low, middle, high)
  final String sensitivity;

  UpdateHumanDetectionSettingsEvent({required this.deviceId, required this.enabled, required this.sensitivity});
}
