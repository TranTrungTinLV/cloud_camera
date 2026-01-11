import 'package:equatable/equatable.dart';

/// Entity đại diện cho NB-IoT device
class NBDeviceEntity extends Equatable {
  final String? deviceToken; // hid từ QR code
  final String? deviceId;
  final String? deviceName;
  final String? actionName;
  final Map<String, dynamic>? actionData;
  final String? timeZone;
  final int? spaceId; // gid
  final bool isBindingSuccess;
  

  const NBDeviceEntity({
    this.deviceToken,
    this.deviceId,
    this.deviceName,
    this.actionName,
    this.actionData,
    this.timeZone,
    this.spaceId,
    this.isBindingSuccess = false,
  });

  /// Factory method để tạo từ QR parse result
  factory NBDeviceEntity.fromQRParseResult(Map<String, dynamic> qrData) {
    return NBDeviceEntity(
      actionName: qrData['actionName'] as String?,
      actionData: qrData['actionData'] as Map<String, dynamic>?,
      deviceToken: _extractDeviceToken(qrData),
    );
  }

  /// Factory method để tạo từ binding result
  factory NBDeviceEntity.fromBindingResult(Map<String, dynamic> bindResult) {
    return NBDeviceEntity(
      deviceId: bindResult['deviceId'] as String?,
      deviceName: bindResult['deviceName'] as String?,
      isBindingSuccess: bindResult['success'] as bool? ?? false,
    );
  }

  /// Extract device token từ QR parse result
  static String? _extractDeviceToken(Map<String, dynamic> qrData) {
    final actionData = qrData['actionData'] as Map<String, dynamic>?;
    return actionData?['hid'] as String? ?? actionData?['deviceToken'] as String?;
  }

  /// Kiểm tra xem có đủ thông tin để bind không
  bool get canBind => deviceToken != null && timeZone != null && spaceId != null;

  /// Copy with method
  NBDeviceEntity copyWith({
    String? deviceToken,
    String? deviceId,
    String? deviceName,
    String? actionName,
    Map<String, dynamic>? actionData,
    String? timeZone,
    int? spaceId,
    bool? isBindingSuccess,
  }) {
    return NBDeviceEntity(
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

  @override
  List<Object?> get props => [
    deviceToken,
    deviceId,
    deviceName,
    actionName,
    actionData,
    timeZone,
    spaceId,
    isBindingSuccess,
  ];
}
