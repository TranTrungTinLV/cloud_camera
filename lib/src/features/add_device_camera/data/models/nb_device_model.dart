import '../../domain/entities/nb_device_entity.dart';

/// Model cho NB-IoT device, kế thừa từ entity
class NBDeviceModel extends NBDeviceEntity {
  const NBDeviceModel({
    super.deviceToken,
    super.deviceId,
    super.deviceName,
    super.actionName,
    super.actionData,
    super.timeZone,
    super.spaceId,
    super.isBindingSuccess,
  });

  /// Factory method để tạo từ JSON response từ native iOS
  factory NBDeviceModel.fromJson(Map<String, dynamic> json) {
    return NBDeviceModel(
      deviceToken: json['deviceToken'] as String?,
      deviceId: json['deviceId'] as String?,
      deviceName: json['deviceName'] as String?,
      actionName: json['actionName'] as String?,
      actionData: json['actionData'] as Map<String, dynamic>?,
      timeZone: json['timeZone'] as String?,
      spaceId: json['spaceId'] as int?,
      isBindingSuccess: json['success'] as bool? ?? false,
    );
  }

  /// Factory method để tạo từ QR parse result
  factory NBDeviceModel.fromQRParseResult(Map<String, dynamic> qrData) {
    final actionData = qrData['actionData'] as Map<String, dynamic>?;
    final deviceToken = actionData?['hid'] as String? ?? actionData?['deviceToken'] as String?;

    return NBDeviceModel(actionName: qrData['actionName'] as String?, actionData: actionData, deviceToken: deviceToken);
  }

  /// Factory method để tạo từ binding result
  factory NBDeviceModel.fromBindingResult(Map<String, dynamic> bindResult) {
    return NBDeviceModel(
      deviceId: bindResult['deviceId'] as String?,
      deviceName: bindResult['deviceName'] as String?,
      isBindingSuccess: bindResult['success'] as bool? ?? false,
    );
  }

  /// Chuyển đổi model thành JSON
  Map<String, dynamic> toJson() {
    return {
      'deviceToken': deviceToken,
      'deviceId': deviceId,
      'deviceName': deviceName,
      'actionName': actionName,
      'actionData': actionData,
      'timeZone': timeZone,
      'spaceId': spaceId,
      'success': isBindingSuccess,
    };
  }

  /// Copy with method cho model
  @override
  NBDeviceModel copyWith({
    String? deviceToken,
    String? deviceId,
    String? deviceName,
    String? actionName,
    Map<String, dynamic>? actionData,
    String? timeZone,
    int? spaceId,
    bool? isBindingSuccess,
  }) {
    return NBDeviceModel(
      deviceToken: deviceToken ?? this.deviceToken,
      deviceId: deviceId ?? this.deviceId,
      deviceName: deviceName ?? this.deviceName,
      actionName: actionName ?? this.actionName,
      actionData: actionData ?? this.actionData,
      timeZone: timeZone ?? this.timeZone,
      spaceId: spaceId ?? this.spaceId,
      isBindingSuccess: isBindingSuccess ?? this.isBindingSuccess,
    );
  }

  /// Chuyển đổi model thành entity
  NBDeviceEntity toEntity() {
    return NBDeviceEntity(
      deviceToken: deviceToken,
      deviceId: deviceId,
      deviceName: deviceName,
      actionName: actionName,
      actionData: actionData,
      timeZone: timeZone,
      spaceId: spaceId,
      isBindingSuccess: isBindingSuccess,
    );
  }
}
