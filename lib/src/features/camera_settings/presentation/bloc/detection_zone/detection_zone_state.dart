import 'package:flutter/material.dart';

// Lớp trừu tượng cho tất cả các trạng thái liên quan đến khu vực phát hiện
abstract class DetectionZoneState {}

// Trạng thái ban đầu
class DetectionZoneInitial extends DetectionZoneState {}

// Trạng thái đang tải dữ liệu
class DetectionZoneLoading extends DetectionZoneState {}

// Trạng thái đã tải xong cấu hình khu vực phát hiện
class DetectionZoneLoaded extends DetectionZoneState {
  // Danh sách các điểm xác định khu vực phát hiện
  final List<Offset> points;

  // Trạng thái bật/tắt
  final bool enabled;

  // Độ nhạy
  final String sensitivity;

  // Thiết bị có hỗ trợ tính năng
  final bool isSupported;

  DetectionZoneLoaded({
    required this.points,
    required this.enabled,
    required this.sensitivity,
    this.isSupported = true,
  });
}

// Trạng thái cập nhật thành công
class DetectionZoneUpdateSuccess extends DetectionZoneState {
  // Danh sách các điểm xác định khu vực phát hiện sau khi cập nhật
  final List<Offset> points;

  // Trạng thái bật/tắt sau khi cập nhật
  final bool enabled;

  // Độ nhạy sau khi cập nhật
  final String sensitivity;

  DetectionZoneUpdateSuccess({required this.points, required this.enabled, required this.sensitivity});
}

// Trạng thái lỗi
class DetectionZoneError extends DetectionZoneState {
  // Thông báo lỗi
  final String message;

  DetectionZoneError({required this.message});
}
