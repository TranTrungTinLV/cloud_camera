/// -------------------------------------------------------------------------
/// 📁 device_addition_flow_event.dart
///
/// ✅ Mục đích:
/// Định nghĩa các events cho luồng thêm thiết bị.
/// Bao gồm: bắt đầu luồng, hủy luồng, retry, và cập nhật alias.
/// -------------------------------------------------------------------------
library;

import 'package:equatable/equatable.dart';

abstract class DeviceAdditionFlowEvent extends Equatable {
  const DeviceAdditionFlowEvent();

  @override
  List<Object?> get props => [];
}

/// Event bắt đầu luồng thêm thiết bị
class StartDeviceAdditionFlowEvent extends DeviceAdditionFlowEvent {
  /// Tên WiFi
  final String ssid;

  /// Mật khẩu WiFi
  final String password;

  /// Tên thiết bị do người dùng đặt
  final String deviceAlias;

  /// Thời gian timeout (giây)
  final int timeoutSeconds;

  const StartDeviceAdditionFlowEvent({
    required this.ssid,
    required this.password,
    required this.deviceAlias,
    this.timeoutSeconds = 300,
  });

  @override
  List<Object?> get props => [ssid, password, deviceAlias, timeoutSeconds];
}

/// Event hủy luồng thêm thiết bị
class CancelDeviceAdditionFlowEvent extends DeviceAdditionFlowEvent {
  const CancelDeviceAdditionFlowEvent();
}

/// Event thử lại luồng thêm thiết bị
class RetryDeviceAdditionFlowEvent extends DeviceAdditionFlowEvent {
  const RetryDeviceAdditionFlowEvent();
}

/// Event cập nhật alias thiết bị
class UpdateDeviceAliasEvent extends DeviceAdditionFlowEvent {
  /// Alias mới cho thiết bị
  final String newAlias;

  const UpdateDeviceAliasEvent({required this.newAlias});

  @override
  List<Object?> get props => [newAlias];
}

/// Event reset trạng thái về ban đầu
class ResetDeviceAdditionFlowEvent extends DeviceAdditionFlowEvent {
  const ResetDeviceAdditionFlowEvent();
}

// createHomeManagement
class CreateHomeManagementEvent extends DeviceAdditionFlowEvent {
  final String lat;
  final String lon;
  final String geoName;
  final String? qrUrl; // thêm vào đây luôn
  const CreateHomeManagementEvent({required this.lat, required this.lon, required this.geoName, this.qrUrl});
}

// GetTokenHomeID
class GetTokened extends DeviceAdditionFlowEvent {
  final int homeId;

  const GetTokened(this.homeId);
}

// OnlyGetToken (chỉ lấy token không thực hiện thêm actions)
class OnlyGetTokened extends DeviceAdditionFlowEvent {
  final int homeId;

  const OnlyGetTokened(this.homeId);
}

class ConfigWifiDeviced extends DeviceAdditionFlowEvent {
  final String? ssid;
  final String? password;
  final String token;
  final int timeout;
  const ConfigWifiDeviced(this.ssid, this.password, this.token, this.timeout);
}

class ScanQRPared extends DeviceAdditionFlowEvent {
  final String url;
  final int homeId;
  const ScanQRPared({required this.url, required this.homeId});
}

class ListenForPairingEvent extends DeviceAdditionFlowEvent {}

class FetchDeviceListEvent extends DeviceAdditionFlowEvent {
  final int homeId;
  const FetchDeviceListEvent(this.homeId);
}
