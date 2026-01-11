import 'package:camera_app/src/features/camera_settings/domain/entities/setting_entity.dart';

class ViewNightEntity extends SettingEntity {
  final String deviceCode;
  final bool enabled;
  final bool faceClarityEnabled; // thêm dòng này
  ViewNightEntity({
    required this.deviceCode,
    required this.enabled,
    required super.title,
    required super.description,
    required this.faceClarityEnabled, // truyền thêm nếu có
    super.titleKey,
    super.descriptionKey,
    super.did,
  });
}

/// Model đại diện cho từng chế độ xem ban đêm (Night View Mode)
class ViewNightModel extends ViewNightEntity {
  ViewNightModel({
    required super.title,
    required String super.description,
    super.titleKey,
    super.descriptionKey,
    required super.deviceCode,
    required super.faceClarityEnabled,
    required super.enabled,
    super.did,
  });

  /// Tạo đối tượng từ Map (dùng cho JSON hoặc MethodChannel)
  factory ViewNightModel.fromMap(Map<String, dynamic> map) {
    return ViewNightModel(
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      titleKey: map['key'],
      descriptionKey: map['key'] != null ? '${map['key']}_desc' : null,
      deviceCode: map['deviceCode'] ?? '',
      enabled: map['enabled'] ?? false,
      did: map['did'],
      faceClarityEnabled: map['faceClarityEnabled'] ?? false, // ✅ thêm dòng này
    );
  }

  /// Convert đối tượng thành Map (để gửi về native hoặc API)
  Map<String, dynamic> toMap() {
    return {
      'key': titleKey,
      'title': title,
      'description': description,
      'deviceCode': deviceCode,
      'enabled': enabled,
      'did': did,
      'faceClarityEnabled': faceClarityEnabled,
    };
  }
}
