import 'package:camera_app/src/features/camera_settings/domain/entities/detection_zone.dart';
import 'package:camera_app/src/features/camera_settings/domain/repositories/detection_zone_repository.dart';
import 'package:flutter/material.dart';

// Use case để cập nhật cấu hình khu vực phát hiện
class UpdateDetectionZoneConfigUseCase {
  final DetectionZoneRepository repository;

  UpdateDetectionZoneConfigUseCase(this.repository);

  // Phương thức call để cập nhật cấu hình dưới dạng DetectionZoneConfig
  Future<bool> call(String deviceId, String channelId, DetectionZoneConfig config) async {
    return await repository.updateDetectionZoneConfig(deviceId, channelId, config);
  }

  // Phương thức để cập nhật cấu hình dưới dạng List<Offset>
  Future<bool> updatePoints(
    String deviceId,
    String channelId,
    List<Offset> points, {
    bool enabled = true,
    String sensitivity = 'middle',
  }) async {
    final config = repository.convertPointsToConfig(points, enabled: enabled, sensitivity: sensitivity);
    return await repository.updateDetectionZoneConfig(deviceId, channelId, config);
  }
}
