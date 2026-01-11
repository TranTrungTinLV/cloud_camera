// Lớp trừu tượng cho tất cả các trạng thái liên quan đến phát hiện hình người
abstract class HumanDetectionState {}

// Trạng thái ban đầu khi chưa tương tác với tính năng
class HumanDetectionInitial extends HumanDetectionState {}

// Trạng thái đang tải dữ liệu (đang lấy hoặc cập nhật cài đặt)
class HumanDetectionLoading extends HumanDetectionState {}

// Trạng thái đã tải xong cài đặt phát hiện hình người
class HumanDetectionLoaded extends HumanDetectionState {
  // Trạng thái bật/tắt tính năng
  final bool isEnabled;

  // Độ nhạy hiện tại (low, middle, high)
  final String sensitivity;

  // Thiết bị có hỗ trợ tính năng này không
  final bool isSupported;

  HumanDetectionLoaded({required this.isEnabled, required this.sensitivity, required this.isSupported});
}

// Trạng thái cập nhật cài đặt thành công
class HumanDetectionUpdateSuccess extends HumanDetectionState {
  // Trạng thái bật/tắt sau khi cập nhật
  final bool isEnabled;

  // Độ nhạy sau khi cập nhật
  final String sensitivity;

  HumanDetectionUpdateSuccess({required this.isEnabled, required this.sensitivity});
}

// Trạng thái xảy ra lỗi
class HumanDetectionError extends HumanDetectionState {
  // Thông báo lỗi
  final String message;

  HumanDetectionError({required this.message});
}
