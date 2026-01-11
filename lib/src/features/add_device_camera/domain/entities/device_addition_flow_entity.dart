/// -------------------------------------------------------------------------
/// 📁 device_addition_flow_entity.dart
///
/// ✅ Mục đích:
/// Entity chứa thông tin trạng thái và dữ liệu của luồng thêm thiết bị.
/// Theo dõi các bước từ tạo QR, nhận UDP, P2P connection đến authentication.
/// -------------------------------------------------------------------------
library;

import 'package:equatable/equatable.dart';

/// Trạng thái các bước trong luồng thêm thiết bị
enum DeviceAdditionStep {
  /// Bước 1: Tạo QR code với thông tin WiFi
  qrGeneration,

  /// Bước 2: Chờ thiết bị quét QR và kết nối WiFi
  waitingForDeviceScan,

  /// Bước 3: Lắng nghe UDP broadcast để nhận DID
  listeningForUdpBroadcast,

  /// Bước 4: Thiết lập kết nối P2P
  establishingP2pConnection,

  /// Bước 5: Xác thực thiết bị V1
  authenticationV1,

  /// Bước 6: Xác thực thiết bị V2 (nếu cần)
  authenticationV2,

  /// Bước 7: Lấy danh sách thiết bị và kiểm tra quyền sở hữu
  checkingDeviceOwnership,

  /// Bước 8: Thêm thiết bị vào tài khoản người dùng
  addingToUserAccount,

  /// Hoàn thành
  completed,

  /// Lỗi
  error
}

class DeviceAdditionFlowEntity extends Equatable {
  /// Bước hiện tại của luồng thêm thiết bị
  final DeviceAdditionStep currentStep;

  /// Thông tin cấu hình QR
  final String? qrConfig;

  /// Device ID nhận được từ UDP broadcast
  final String? deviceId;

  /// Device Name nhận được từ UDP broadcast
  final String? deviceName;

  /// Địa chỉ IP của thiết bị
  final String? deviceIpAddress;

  /// Cổng của thiết bị
  final int? devicePort;

  /// Key sử dụng trong quá trình authentication
  final String? authKey;

  /// Secret string cho authentication V2
  final String? secretString;

  /// Thông báo lỗi (nếu có)
  final String? errorMessage;

  /// Thời gian bắt đầu luồng
  final DateTime? startTime;

  /// Alias cho thiết bị (do người dùng đặt)
  final String? deviceAlias;

  /// Cho biết thiết bị có thể bind/unbind không
  final bool? canBindUnbind;

  const DeviceAdditionFlowEntity({
    required this.currentStep,
    this.qrConfig,
    this.deviceId,
    this.deviceName,
    this.deviceIpAddress,
    this.devicePort,
    this.authKey,
    this.secretString,
    this.errorMessage,
    this.startTime,
    this.deviceAlias,
    this.canBindUnbind,
  });

  /// Copy with method để cập nhật trạng thái
  DeviceAdditionFlowEntity copyWith({
    DeviceAdditionStep? currentStep,
    String? qrConfig,
    String? deviceId,
    String? deviceName,
    String? deviceIpAddress,
    int? devicePort,
    String? authKey,
    String? secretString,
    String? errorMessage,
    DateTime? startTime,
    String? deviceAlias,
    bool? canBindUnbind,
  }) {
    return DeviceAdditionFlowEntity(
      currentStep: currentStep ?? this.currentStep,
      qrConfig: qrConfig ?? this.qrConfig,
      deviceId: deviceId ?? this.deviceId,
      deviceName: deviceName ?? this.deviceName,
      deviceIpAddress: deviceIpAddress ?? this.deviceIpAddress,
      devicePort: devicePort ?? this.devicePort,
      authKey: authKey ?? this.authKey,
      secretString: secretString ?? this.secretString,
      errorMessage: errorMessage ?? this.errorMessage,
      startTime: startTime ?? this.startTime,
      deviceAlias: deviceAlias ?? this.deviceAlias,
      canBindUnbind: canBindUnbind ?? this.canBindUnbind,
    );
  }

  @override
  List<Object?> get props => [
        currentStep,
        qrConfig,
        deviceId,
        deviceName,
        deviceIpAddress,
        devicePort,
        authKey,
        secretString,
        errorMessage,
        startTime,
        deviceAlias,
        canBindUnbind,
      ];

  @override
  String toString() {
    return 'DeviceAdditionFlowEntity(currentStep: $currentStep, deviceId: $deviceId, deviceName: $deviceName, errorMessage: $errorMessage)';
  }
}
