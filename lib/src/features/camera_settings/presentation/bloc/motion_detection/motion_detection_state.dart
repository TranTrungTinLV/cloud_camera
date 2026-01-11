// Lớp trừu tượng cho tất cả các trạng thái liên quan đến phát hiện chuyển động
abstract class MotionDetectionState {}

// Trạng thái ban đầu khi chưa tương tác với tính năng
class MotionDetectionInitial extends MotionDetectionState {}

// Trạng thái đang tải dữ liệu (đang lấy hoặc cập nhật cài đặt)
class MotionDetectionLoading extends MotionDetectionState {}

// Trạng thái đã tải xong cài đặt phát hiện chuyển động
class MotionDetectionLoaded extends MotionDetectionState {
  // Trạng thái bật/tắt tính năng
  final bool isEnabled;

  // Độ nhạy hiện tại (lowest, lower, low, middle, high, higher, highest)
  final String sensitivity;

  // Thiết bị có hỗ trợ tính năng này không
  final bool isSupported;

  MotionDetectionLoaded({required this.isEnabled, required this.sensitivity, required this.isSupported});
}

// Trạng thái cập nhật cài đặt thành công
class MotionDetectionUpdateSuccess extends MotionDetectionState {
  // Trạng thái bật/tắt sau khi cập nhật
  final bool isEnabled;

  // Độ nhạy sau khi cập nhật
  final String sensitivity;

  MotionDetectionUpdateSuccess({required this.isEnabled, required this.sensitivity});
}

// Trạng thái xảy ra lỗi
class MotionDetectionError extends MotionDetectionState {
  // Thông báo lỗi
  final String message;

  MotionDetectionError({required this.message});
}
