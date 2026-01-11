import '../../domain/entities/doorbell_call.dart';

/// Data model for doorbell call from native layer
class DoorbellCallModel extends DoorbellCall {
  const DoorbellCallModel({
    required super.messageId,
    required super.deviceId,
    required super.deviceName,
    required super.type,
    required super.time,
    required super.status,
  });

  /// Create from JSON map from native MethodChannel
  factory DoorbellCallModel.fromJson(Map<String, dynamic> json) {
    return DoorbellCallModel(
      messageId: json['messageId'] as String? ?? '',
      deviceId: json['deviceId'] as String? ?? '',
      deviceName: json['deviceName'] as String? ?? '',
      type: json['type'] as String? ?? 'doorbell',
      time: json['time'] != null
          ? DateTime.fromMillisecondsSinceEpoch((json['time'] as int) * 1000)
          : DateTime.now(),
      status: CallStatus.fromString(json['status'] as String? ?? 'RINGING'),
    );
  }

  /// Convert to JSON map for native MethodChannel
  Map<String, dynamic> toJson() {
    return {
      'messageId': messageId,
      'deviceId': deviceId,
      'deviceName': deviceName,
      'type': type,
      'time': time.millisecondsSinceEpoch ~/ 1000,
      'status': status.name.toUpperCase(),
    };
  }

  /// Create from entity
  factory DoorbellCallModel.fromEntity(DoorbellCall entity) {
    return DoorbellCallModel(
      messageId: entity.messageId,
      deviceId: entity.deviceId,
      deviceName: entity.deviceName,
      type: entity.type,
      time: entity.time,
      status: entity.status,
    );
  }

  /// Convert to entity
  DoorbellCall toEntity() {
    return DoorbellCall(
      messageId: messageId,
      deviceId: deviceId,
      deviceName: deviceName,
      type: type,
      time: time,
      status: status,
    );
  }
}

/// Event data model for doorbell events from native EventChannel
class DoorbellEventModel {
  final DoorbellEventType eventType;
  final Map<String, dynamic> data;

  const DoorbellEventModel({
    required this.eventType,
    required this.data,
  });

  factory DoorbellEventModel.fromJson(Map<String, dynamic> json) {
    return DoorbellEventModel(
      eventType: DoorbellEventType.fromString(json['event'] as String? ?? ''),
      data: (json['data'] as Map<dynamic, dynamic>?)?.cast<String, dynamic>() ?? {},
    );
  }

  /// Get DoorbellCallModel from event data if available
  DoorbellCallModel? get callModel {
    if (data.isEmpty) return null;
    try {
      return DoorbellCallModel.fromJson(data);
    } catch (e) {
      return null;
    }
  }

  /// Get messageId from event data
  String? get messageId => data['messageId'] as String?;

  /// Check if call was canceled due to timeout
  bool get isTimeout => data['isTimeout'] == true;
}
