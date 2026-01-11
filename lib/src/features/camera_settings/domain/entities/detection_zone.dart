import 'package:flutter/material.dart';

// Entity class đại diện cho một khu vực phát hiện
class DetectionZone {
  final int id;
  final double topLeftX;
  final double topLeftY;
  final double bottomRightX;
  final double bottomRightY;

  DetectionZone({
    required this.id,
    required this.topLeftX,
    required this.topLeftY,
    required this.bottomRightX,
    required this.bottomRightY,
  });

  // Factory để tạo từ Map/JSON
  factory DetectionZone.fromJson(Map<String, dynamic> json) {
    return DetectionZone(
      id: json['ID'],
      topLeftX: json['TopLeftX'].toDouble(),
      topLeftY: json['TopLeftY'].toDouble(),
      bottomRightX: json['BottomRightX'].toDouble(),
      bottomRightY: json['BottomRightY'].toDouble(),
    );
  }

  // Chuyển đổi thành Map/JSON
  Map<String, dynamic> toJson() {
    return {
      'ID': id,
      '_Version': 1.0,
      'TopLeftX': topLeftX,
      'TopLeftY': topLeftY,
      'BottomRightX': bottomRightX,
      'BottomRightY': bottomRightY,
    };
  }

  // Phương thức hỗ trợ chuyển đổi từ/đến danh sách điểm
  // Điểm trong Flutter thường được biểu diễn dưới dạng List<Offset>
  // Nhưng API yêu cầu định dạng TopLeft và BottomRight
  static DetectionZone fromPoints(List<Offset> points) {
    if (points.isEmpty) {
      return DetectionZone(id: 1, topLeftX: 0, topLeftY: 0, bottomRightX: 703, bottomRightY: 575);
    }

    // Tìm các giá trị min/max từ danh sách điểm
    double minX = double.infinity;
    double minY = double.infinity;
    double maxX = double.negativeInfinity;
    double maxY = double.negativeInfinity;

    for (var point in points) {
      if (point.dx < minX) minX = point.dx;
      if (point.dy < minY) minY = point.dy;
      if (point.dx > maxX) maxX = point.dx;
      if (point.dy > maxY) maxY = point.dy;
    }

    return DetectionZone(
      id: 1, // Mặc định ID = 1
      topLeftX: minX,
      topLeftY: minY,
      bottomRightX: maxX,
      bottomRightY: maxY,
    );
  }

  // Chuyển đổi từ DetectionZone sang List<Offset>
  List<Offset> toPoints() {
    // Tạo 6 điểm đa giác từ vùng chữ nhật
    return [
      Offset(topLeftX, topLeftY), // Top-left
      Offset((topLeftX + bottomRightX) / 2, topLeftY), // Top-middle
      Offset(bottomRightX, topLeftY), // Top-right
      Offset(bottomRightX, bottomRightY), // Bottom-right
      Offset((topLeftX + bottomRightX) / 2, bottomRightY), // Bottom-middle
      Offset(topLeftX, bottomRightY), // Bottom-left
    ];
  }
}

// Lớp bao bọc tất cả các khu vực phát hiện
class DetectionZoneConfig {
  final bool enabled;
  final String sensitivity;
  final List<DetectionZone> zones;

  DetectionZoneConfig({required this.enabled, required this.sensitivity, required this.zones});

  // Factory để tạo từ Map/JSON
  factory DetectionZoneConfig.fromJson(Map<String, dynamic> json) {
    List<DetectionZone> zonesList = [];

    if (json.containsKey('PeopleDetectRegionList') &&
        json['PeopleDetectRegionList'] != null &&
        json['PeopleDetectRegionList'].containsKey('Region')) {
      // Nếu chỉ có một vùng
      if (json['PeopleDetectRegionList']['Region'] is Map) {
        zonesList.add(DetectionZone.fromJson(json['PeopleDetectRegionList']['Region']));
      }
      // Nếu có nhiều vùng
      else if (json['PeopleDetectRegionList']['Region'] is List) {
        for (var zone in json['PeopleDetectRegionList']['Region']) {
          zonesList.add(DetectionZone.fromJson(zone));
        }
      }
    }

    return DetectionZoneConfig(
      enabled: json['Enable'] ?? false,
      sensitivity: json['Senstive'] ?? 'middle',
      zones: zonesList,
    );
  }

  // Chuyển đổi thành Map/JSON
  Map<String, dynamic> toJson() {
    var zonesJson = zones.length == 1 ? zones.first.toJson() : zones.map((zone) => zone.toJson()).toList();

    return {
      'PeopleDetectRegionList': {'_Version': 1.0, 'Region': zonesJson},
      '_Version': 1.0,
      '__name': 'PeopleDetect',
      'Enable': enabled,
      'Senstive': sensitivity,
    };
  }

  // Helper để tạo config từ danh sách điểm
  static DetectionZoneConfig fromPoints(List<Offset> points, {bool enabled = true, String sensitivity = 'middle'}) {
    return DetectionZoneConfig(enabled: enabled, sensitivity: sensitivity, zones: [DetectionZone.fromPoints(points)]);
  }
}

// Extension để sử dụng Offset từ Flutter
extension DetectionZoneUtils on List<Offset> {
  // Chuyển danh sách điểm thành cấu hình zone
  DetectionZoneConfig toDetectionConfig({bool enabled = true, String sensitivity = 'middle'}) {
    return DetectionZoneConfig.fromPoints(this, enabled: enabled, sensitivity: sensitivity);
  }
}
