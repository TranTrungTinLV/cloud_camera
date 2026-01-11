import 'package:camera_app/src/features/camera_settings/data/datasources/detection_zone_data_source.dart';
import 'package:camera_app/src/features/camera_settings/domain/entities/detection_zone.dart';
import 'package:camera_app/src/features/camera_settings/domain/repositories/detection_zone_repository.dart';
import 'package:flutter/material.dart';

// Triển khai repository cho chức năng phát hiện khu vực
class DetectionZoneRepositoryImpl implements DetectionZoneRepository {
  final DetectionZoneDataSource dataSource;

  DetectionZoneRepositoryImpl(this.dataSource);

  @override
  Future<DetectionZoneConfig> getDetectionZoneConfig(String deviceId, String channelId) async {
    final jsonData = await dataSource.getDetectionZoneConfig(deviceId, channelId);
    return DetectionZoneConfig.fromJson(jsonData);
  }

  @override
  Future<bool> updateDetectionZoneConfig(String deviceId, String channelId, DetectionZoneConfig config) async {
    final jsonData = config.toJson();
    return await dataSource.updateDetectionZoneConfig(deviceId, channelId, jsonData);
  }

  @override
  DetectionZoneConfig convertPointsToConfig(List<Offset> points, {bool enabled = true, String sensitivity = 'medium'}) {
    return DetectionZoneConfig.fromPoints(points, enabled: enabled, sensitivity: sensitivity);
  }

  @override
  List<Offset> convertConfigToPoints(DetectionZoneConfig config) {
    if (config.zones.isEmpty) {
      return [];
    }

    // Nếu có nhiều zone, ta chỉ lấy zone đầu tiên
    return config.zones.first.toPoints();
  }
}
