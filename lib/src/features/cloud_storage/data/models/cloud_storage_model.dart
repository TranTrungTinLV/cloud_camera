import 'package:camera_app/src/features/cloud_storage/domain/entities/cloud_storage_entity.dart';

/// Model cho Cloud Storage Request
class CloudStorageModel extends CloudStorageEntity {
  const CloudStorageModel({required super.deviceId, required super.homeId, super.language, super.categoryCode});

  /// Chuyển đổi sang Map để gửi qua Platform Channel
  Map<String, dynamic> toMap() {
    final map = {'deviceId': deviceId, 'homeId': homeId, 'language': language, 'categoryCode': categoryCode};
    print("🔍 CloudStorageModel.toMap(): $map");
    return map;
  }

  /// Tạo từ Entity
  factory CloudStorageModel.fromEntity(CloudStorageEntity entity) {
    return CloudStorageModel(
      deviceId: entity.deviceId,
      homeId: entity.homeId,
      language: entity.language,
      categoryCode: entity.categoryCode,
    );
  }
}

/// Model cho Cloud Storage Result
class CloudStorageResultModel extends CloudStorageResultEntity {
  const CloudStorageResultModel({required super.success, super.message, super.error});

  /// Tạo từ Map nhận từ Platform Channel
  factory CloudStorageResultModel.fromMap(Map<String, dynamic> map) {
    return CloudStorageResultModel(
      success: map['success'] as bool? ?? false,
      message: map['message'] as String?,
      error: map['error'] as String?,
    );
  }

  /// Tạo Entity từ Model
  CloudStorageResultEntity toEntity() {
    return CloudStorageResultEntity(success: success, message: message, error: error);
  }
}

/// Model cho Cloud Storage Event
class CloudStorageEventModel extends CloudStorageEventEntity {
  const CloudStorageEventModel({required super.eventType, super.deviceId, super.message});

  /// Tạo từ Map nhận từ Event Channel
  factory CloudStorageEventModel.fromMap(Map<String, dynamic> map) {
    return CloudStorageEventModel(
      eventType: map['event'] as String? ?? 'unknown',
      deviceId: map['deviceId'] as String?,
      message: map['message'] as String?,
    );
  }

  /// Tạo Entity từ Model
  CloudStorageEventEntity toEntity() {
    return CloudStorageEventEntity(eventType: eventType, deviceId: deviceId, message: message);
  }
}
