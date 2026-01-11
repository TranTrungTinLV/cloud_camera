import 'package:equatable/equatable.dart';

// Trạng thái của màn hình cấu hình thời gian phát hiện
enum DetectionTimeStatus { initial, loading, success, failure }

// Lớp chứa thông tin trạng thái của màn hình
class DetectionTimeState extends Equatable {
  // Trạng thái hiện tại
  final DetectionTimeStatus status;
  // Cài đặt thời gian phát hiện
  final Map<String, dynamic> settings;
  // Thông báo lỗi (nếu có)
  final String? errorMessage;
  // Đang lưu cài đặt hay không
  final bool isSaving;

  const DetectionTimeState({
    this.status = DetectionTimeStatus.initial,
    this.settings = const {},
    this.errorMessage,
    this.isSaving = false,
  });

  // Tạo bản sao trạng thái với các giá trị mới (nếu được cung cấp)
  DetectionTimeState copyWith({
    DetectionTimeStatus? status,
    Map<String, dynamic>? settings,
    String? errorMessage,
    bool? isSaving,
  }) {
    return DetectionTimeState(
      status: status ?? this.status,
      settings: settings ?? this.settings,
      errorMessage: errorMessage ?? this.errorMessage,
      isSaving: isSaving ?? this.isSaving,
    );
  }

  // Trạng thái chế độ ban đêm
  bool get isEveningModeEnabled =>
      settings['eveningMode'] != null ? settings['eveningMode']['enabled'] ?? false : false;

  // Trạng thái chế độ ban ngày
  bool get isDayTimeModeEnabled =>
      settings['dayTimeMode'] != null ? settings['dayTimeMode']['enabled'] ?? false : false;

  // Cài đặt thời gian tùy chỉnh
  Map<String, dynamic>? get customTimeSettings {
    if (settings['customMode'] == null) {
      return null;
    }

    // Không ép kiểu trực tiếp để tránh lỗi
    final customMode = settings['customMode'];
    if (customMode is! Map) {
      return null;
    }

    // Kiểm tra nếu chế độ tùy chỉnh được bật
    final bool enabled = customMode['enabled'] ?? false;

    // Trả về null nếu không được bật
    if (!enabled) {
      return null;
    }

    // Chuyển đổi Map<dynamic, dynamic> thành Map<String, dynamic>
    final Map<String, dynamic> result = {};
    customMode.forEach((key, value) {
      if (key is String) {
        result[key] = value;
      }
    });

    return result;
  }

  @override
  List<Object?> get props => [status, settings, errorMessage, isSaving];
}
