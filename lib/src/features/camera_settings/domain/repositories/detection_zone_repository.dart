import 'package:camera_app/src/features/camera_settings/domain/entities/detection_zone.dart';
import 'package:flutter/material.dart';

// Repository interface cho chức năng phát hiện khu vực
abstract class DetectionZoneRepository {
  // Lấy cấu hình khu vực phát hiện từ thiết bị
  Future<DetectionZoneConfig> getDetectionZoneConfig(String deviceId, String channelId);

  // Cập nhật cấu hình khu vực phát hiện lên thiết bị
  Future<bool> updateDetectionZoneConfig(String deviceId, String channelId, DetectionZoneConfig config);

  // Chuyển đổi danh sách điểm thành cấu hình
  DetectionZoneConfig convertPointsToConfig(List<Offset> points, {bool enabled = true, String sensitivity = 'middle'});

  // Chuyển đổi cấu hình thành danh sách điểm
  List<Offset> convertConfigToPoints(DetectionZoneConfig config);
}
