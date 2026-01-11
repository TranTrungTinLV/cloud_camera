import 'package:camera_app/src/features/camera_settings/domain/entities/detection_zone.dart';
import 'package:camera_app/src/features/camera_settings/domain/repositories/detection_zone_repository.dart';
import 'package:flutter/material.dart';

// Use case để lấy cấu hình khu vực phát hiện
class GetDetectionZoneConfigUseCase {
  final DetectionZoneRepository repository;

  GetDetectionZoneConfigUseCase(this.repository);

  // Phương thức call để lấy cấu hình dưới dạng DetectionZoneConfig
  Future<DetectionZoneConfig> call(String deviceId, String channelId) async {
    return await repository.getDetectionZoneConfig(deviceId, channelId);
  }

  // Phương thức để lấy cấu hình dưới dạng List<Offset>
  Future<List<Offset>> getPoints(String deviceId, String channelId) async {
    final config = await repository.getDetectionZoneConfig(deviceId, channelId);
    return repository.convertConfigToPoints(config);
  }
}
