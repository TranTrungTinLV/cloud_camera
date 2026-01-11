import 'package:flutter/material.dart';

// Lớp trừu tượng cho tất cả các sự kiện liên quan đến khu vực phát hiện
abstract class DetectionZoneEvent {}

// Sự kiện để lấy cấu hình khu vực phát hiện
class FetchDetectionZoneEvent extends DetectionZoneEvent {
  // ID của thiết bị
  final String deviceId;

  // ID kênh
  final String channelId;

  FetchDetectionZoneEvent({required this.deviceId, required this.channelId});
}

// Sự kiện cập nhật cấu hình khu vực phát hiện
class UpdateDetectionZoneEvent extends DetectionZoneEvent {
  // ID của thiết bị
  final String deviceId;

  // ID kênh
  final String channelId;

  // Danh sách các điểm xác định khu vực phát hiện
  final List<Offset> points;

  // Trạng thái bật/tắt
  final bool enabled;

  // Độ nhạy
  final String sensitivity;

  UpdateDetectionZoneEvent({
    required this.deviceId,
    required this.channelId,
    required this.points,
    this.enabled = true,
    this.sensitivity = 'middle',
  });
}

// Sự kiện xóa cấu hình khu vực phát hiện
class ClearDetectionZoneEvent extends DetectionZoneEvent {
  // ID của thiết bị
  final String deviceId;

  // ID kênh
  final String channelId;

  // Danh sách các điểm mặc định
  final List<Offset> defaultPoints;

  // Trạng thái bật/tắt
  final bool enabled;

  // Độ nhạy
  final String sensitivity;

  ClearDetectionZoneEvent({
    required this.deviceId,
    required this.channelId,
    required this.defaultPoints,
    this.enabled = true,
    this.sensitivity = 'middle',
  });
}
