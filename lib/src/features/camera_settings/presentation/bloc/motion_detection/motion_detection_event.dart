// Lớp trừu tượng cho tất cả các sự kiện liên quan đến phát hiện chuyển động
abstract class MotionDetectionEvent {}

// Sự kiện để lấy cài đặt phát hiện chuyển động từ thiết bị
class FetchMotionDetectionSettingsEvent extends MotionDetectionEvent {
  // ID của thiết bị cần lấy cài đặt
  final String deviceId;

  // ID kênh của thiết bị
  final String channelId;

  FetchMotionDetectionSettingsEvent({required this.deviceId, required this.channelId});
}

// Sự kiện để cập nhật cài đặt phát hiện chuyển động trên thiết bị
class UpdateMotionDetectionSettingsEvent extends MotionDetectionEvent {
  // ID của thiết bị cần cập nhật
  final String deviceId;

  // ID kênh của thiết bị
  final String channelId;

  // Trạng thái bật/tắt tính năng phát hiện chuyển động
  final bool enabled;

  // Độ nhạy của tính năng (lowest, lower, low, middle, high, higher, highest)
  final String sensitivity;

  UpdateMotionDetectionSettingsEvent({
    required this.deviceId,
    required this.channelId,
    required this.enabled,
    required this.sensitivity,
  });
}
